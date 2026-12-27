<?php

namespace Tests\Feature;

use App\Models\Post;
use App\Models\StudySet;
use App\Models\StudySetBookmark;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * Lists paged with ?page= must show every item exactly once, also when
 * many were made in the same second (imports, seeded official content).
 * Without a unique tie-breaker MySQL may order equal rows differently on
 * each page, so items are skipped or shown twice.
 */
class ListPagingTest extends TestCase
{
    use RefreshDatabase;

    private const COUNT = 45;

    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();
        $this->owner = User::factory()->create();
        $second = now()->subHour()->startOfSecond();

        for ($i = 0; $i < self::COUNT; $i++) {
            $set = StudySet::create(['user_id' => $this->owner->id, 'title' => "Set {$i}", 'visible_to' => 'everyone']);
            Post::create(['user_id' => $this->owner->id, 'body' => "Post {$i}", 'visible_to' => 'everyone']);
            StudySetBookmark::create(['user_id' => $this->owner->id, 'study_set_id' => $set->id]);
            DB::table('study_sessions')->insert(['user_id' => $this->owner->id, 'study_set_id' => $set->id,
                'mode' => 'flashcards', 'cards_count' => 5, 'duration_seconds' => 60, 'local_date' => $second->toDateString(), 'local_hour' => 10, 'weekday' => 1, 'created_at' => $second]);
        }
        foreach (['study_sets', 'posts', 'study_set_bookmarks'] as $table) {
            DB::table($table)->update(['created_at' => $second, 'updated_at' => $second]);
        }
    }

    public static function lists(): array
    {
        return [
            'my sets' => ['/api/v1/study-sets'],
            'recent sets' => ['/api/v1/study-sets/recent'],
            'saved sets' => ['/api/v1/study-sets/saved'],
            'my posts' => ['/api/v1/posts'],
            'profile sets' => ['/api/v1/users/{owner}/sets'],
            'profile posts' => ['/api/v1/users/{owner}/posts'],
        ];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('lists')]
    public function test_every_item_is_shown_once_across_pages(string $url): void
    {
        $url = str_replace('{owner}', (string) $this->owner->id, $url);
        $seen = [];

        for ($page = 1; $page <= 10; $page++) {
            $ids = $this->asAppUser($this->owner)
                ->getJson("{$url}?per_page=7&page={$page}")
                ->assertOk()
                ->json('data.*.id');
            if (! $ids) {
                break;
            }
            array_push($seen, ...$ids);
        }

        $this->assertSame(self::COUNT, count(array_unique($seen)), 'every item shown');
        $this->assertSame(count($seen), count(array_unique($seen)), 'nothing shown twice');
    }
}
