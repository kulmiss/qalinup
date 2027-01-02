<?php

namespace Tests\Feature;

use App\Http\Controllers\Api\OnboardingController;
use App\Models\Config;
use App\Models\Topic;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The "countries" row is typed by hand in Nova: a mistake must not stop new students. */
class OnboardingCountriesTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_wrong_row_is_left_out(): void
    {
        Config::updateOrCreate(['key' => 'countries'], ['value' => json_encode([
            ['code' => ['SO'], 'name' => 'Wrong'],
            ['code' => 'KE', 'name' => ['a' => 1]],
            ['code' => 'SO', 'name' => 'Somalia'],
        ])]);
        Config::flushMemo();

        $this->assertSame(['KE' => 'KE', 'SO' => 'Somalia'], OnboardingController::countries());

        $this->asAppUser(User::factory()->create())
            ->postJson('/api/v1/onboarding', ['level' => 'university', 'goal' => 'exam', 'country' => 'SO'])
            ->assertOk();
    }

    /** The app shows 40 topics, and one can be gone since it loaded them. */
    public function test_many_topics_or_a_deleted_one_do_not_stop_a_new_student(): void
    {
        $user = User::factory()->create();
        $ids = [];
        for ($i = 1; $i <= 40; $i++) {
            $ids[] = Topic::create(['name' => "Subject {$i}", 'slug' => "subject-{$i}"])->id;
        }
        Topic::whereKey($ids[0])->delete();

        $this->asAppUser($user)
            ->postJson('/api/v1/onboarding', ['level' => 'university', 'goal' => 'exam', 'topic_ids' => [...$ids, $ids[1]]])
            ->assertOk()
            ->assertJsonPath('data.done', true);
        $this->assertEqualsCanonicalizing(array_slice($ids, 1), $user->interests()->pluck('topics.id')->all());
    }
}
