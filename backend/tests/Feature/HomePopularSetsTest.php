<?php

namespace Tests\Feature;

use App\Models\Flashcard;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * Home "Popular sets": most learners (30 days) first, then most cards;
 * sets nobody studied fill up the list. Covers the fill-up path.
 */
class HomePopularSetsTest extends TestCase
{
    use RefreshDatabase;

    public function test_order_and_fill_up(): void
    {
        $me = User::factory()->create();
        $author = User::factory()->create();
        $learners = User::factory()->count(3)->create();

        // 10 freshly updated sets fill "What others are studying" first.
        $make = function (string $title, int $cards, string $updated) use ($author) {
            $set = StudySet::create(['user_id' => $author->id, 'title' => $title, 'visible_to' => 'everyone']);
            for ($i = 0; $i < $cards; $i++) {
                Flashcard::create(['study_set_id' => $set->id, 'term' => "t{$i}", 'definition' => "d{$i}", 'position' => $i]);
            }
            DB::table('study_sets')->where('id', $set->id)->update(['updated_at' => $updated]);

            return $set;
        };
        foreach (range(1, 10) as $i) {
            $make("Fresh {$i}", 3, now()->subMinutes($i)->toDateTimeString());
        }

        $twoLearners = $make('Two learners', 3, now()->subDays(20)->toDateTimeString());
        $oneLearner  = $make('One learner', 9, now()->subDays(21)->toDateTimeString());
        $noneBig     = $make('Nobody, 8 cards', 8, now()->subDays(22)->toDateTimeString());
        $noneSmall   = $make('Nobody, 4 cards', 4, now()->subDays(23)->toDateTimeString());
        $make('Too small', 2, now()->subDays(24)->toDateTimeString());

        $session = fn (User $u, StudySet $s, int $daysAgo) => DB::table('study_sessions')->insert([
            'user_id' => $u->id, 'study_set_id' => $s->id, 'set_owner_id' => $author->id, 'cards_count' => 3,
            'duration_seconds' => 60, 'local_date' => now()->subDays($daysAgo)->toDateString(), 'local_hour' => 10,
            'weekday' => 1, 'created_at' => now()->subDays($daysAgo),
        ]);
        $session($learners[0], $twoLearners, 1);
        $session($learners[1], $twoLearners, 2);
        $session($learners[1], $twoLearners, 3); // same person twice: counts once
        $session($learners[2], $oneLearner, 5);
        $session($learners[0], $noneBig, 45);    // too long ago: doesn't count
        $session($author, $noneSmall, 1);        // the owner: doesn't count

        $popular = collect($this->asAppUser($me)->getJson('/api/v1/home')->assertOk()->json('data.popular_sets'));

        $this->assertSame(
            ['Two learners', 'One learner', 'Nobody, 8 cards', 'Nobody, 4 cards'],
            $popular->pluck('title')->all(),
        );
        $this->assertSame([2, 1, 0, 0], $popular->pluck('learners')->map(fn ($n) => (int) $n)->all());
    }
}
