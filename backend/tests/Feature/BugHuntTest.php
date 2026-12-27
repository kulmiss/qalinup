<?php

namespace Tests\Feature;

use App\Models\Payment;
use App\Models\Plan;
use App\Models\Post;
use App\Models\SponsoredAd;
use App\Models\StudySet;
use App\Models\SupportReport;
use App\Models\User;
use App\Services\WaafiService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Sleep;
use Laravel\Nova\Http\Requests\NovaRequest;
use Tests\TestCase;

/** Bugs found by reading the code, each kept away by a test. */
class BugHuntTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_second_payment_while_one_is_starting_gets_a_clear_answer(): void
    {
        $this->mock(WaafiService::class)->shouldNotReceive('pay');
        $plan = Plan::create(['name' => 'Monthly', 'price' => 2.00, 'days' => 30, 'is_active' => true]);

        $user = User::factory()->create();

        // Another request holds the lock; waiting for it takes no real time.
        Sleep::fake(syncWithCarbon: true);
        $this->assertTrue(Cache::lock("subscribe:{$user->id}", 60)->get());

        $this->asAppUser($user)
            ->postJson('/api/v1/subscription/subscribe', ['plan_id' => $plan->id, 'phone' => '615000009', 'async' => true])
            ->assertOk()
            ->assertJsonPath('status', false)
            ->assertJsonPath('message', 'A payment is already being started. Please wait a moment.');

        $this->assertSame(0, Payment::count());
    }

    public function test_posts_in_search_say_how_many_likes_they_have(): void
    {
        $me = User::factory()->create();
        $post = Post::create(['user_id' => User::factory()->create()->id, 'body' => 'Photosynthesis tips', 'visible_to' => 'everyone']);
        $post->likes()->create(['user_id' => $me->id]);

        $this->asAppUser($me)->getJson('/api/v1/search?q=photosynthesis')
            ->assertOk()
            ->assertJsonPath('data.posts.0.likes_count', 1)
            ->assertJsonPath('data.posts.0.liked_by_me', true);
    }

    public function test_the_home_quiz_never_offers_two_right_answers(): void
    {
        $set = StudySet::create([
            'user_id' => User::factory()->create()->id, 'title' => 'Words',
            'visible_to' => 'everyone', 'editable_by' => 'just_me',
        ]);
        // "bank" has two meanings: both are right.
        foreach ([['bank', 'money'], ['bank', 'river side'], ['cat', 'animal'], ['sun', 'star']] as $i => [$term, $definition]) {
            $set->flashcards()->create(['term' => $term, 'definition' => $definition, 'position' => $i]);
        }

        for ($i = 0; $i < 6; $i++) { // other people get other questions
            $quiz = $this->asAppUser(User::factory()->create())->getJson('/api/v1/home')->assertOk()->json('data.quick_quiz');
            $this->assertCount(3, $quiz['questions']);
            foreach ($quiz['questions'] as $q) {
                if ($q['prompt'] === 'bank') {
                    $this->assertCount(1, array_intersect($q['options'], ['money', 'river side']));
                }
            }
        }
    }

    public function test_every_text_an_admin_types_in_an_ad_survives_a_fresh_start(): void
    {
        $source = file_get_contents(app_path('Console/Commands/FreshStart.php'));
        foreach ((new SponsoredAd())->getFillable() as $column) {
            $this->assertStringContainsString("'{$column}'", $source);
        }
        foreach ((new Plan())->getFillable() as $column) {
            $this->assertStringContainsString("'{$column}'", $source);
        }
    }

    /** Logs are cut at 20 KB: never in the middle of an emoji or arrow. */
    public function test_a_report_with_long_logs_is_saved(): void
    {
        $user = User::factory()->create();

        foreach (['', 'a', 'ab'] as $shift) {
            $this->asAppUser($user)->postJson('/api/v1/support/report', [
                'note'   => 'The app is slow',
                'report' => ['device' => ['model' => 'Pixel 8'], 'logs' => str_repeat('→', 9000) . $shift . 'end'],
            ])->assertOk();

            $logs = SupportReport::latest('id')->first()->report['logs'];
            $this->assertStringEndsWith('→' . $shift . 'end', $logs);
            $this->assertLessThanOrEqual(20000, strlen($logs));
        }
    }

    /** Editing a set in the admin panel must not lose "Everyone can edit". */
    public function test_the_admin_panel_knows_every_way_a_set_can_be_edited(): void
    {
        $field = collect((new \App\Nova\StudySet(new StudySet()))->fields(NovaRequest::create('/')))
            ->first(fn ($f) => ($f->attribute ?? null) === 'editable_by');

        $values = array_column($field->jsonSerialize()['options'], 'value');
        foreach (['just_me', 'everyone', 'people_with_permission'] as $value) {
            $this->assertContains($value, $values);
        }
    }
}
