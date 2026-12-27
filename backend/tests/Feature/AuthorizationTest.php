<?php

namespace Tests\Feature;

use App\Models\Flashcard;
use App\Models\FlashcardProgress;
use App\Models\Payment;
use App\Models\Plan;
use App\Models\Post;
use App\Models\StudySet;
use App\Models\User;
use App\Models\UserNotification;
use App\Services\LeaderboardNotifier;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * One user must NEVER read or change another user's data.
 * Bob tries everything on Alice's things; nothing may work or leak.
 */
class AuthorizationTest extends TestCase
{
    use RefreshDatabase;

    private User $alice;
    private User $bob;
    private StudySet $privateSet;
    private StudySet $publicSet;
    private Post $privatePost;
    private Post $publicPost;

    protected function setUp(): void
    {
        parent::setUp();
        $this->mock(LeaderboardNotifier::class)->shouldIgnoreMissing();

        $this->alice = User::factory()->create();
        $this->bob   = User::factory()->create();

        $this->privateSet = StudySet::create(['user_id' => $this->alice->id, 'title' => 'Alice private', 'visible_to' => 'just_me']);
        $this->publicSet  = StudySet::create(['user_id' => $this->alice->id, 'title' => 'Alice public', 'visible_to' => 'everyone']);
        foreach ([$this->privateSet, $this->publicSet] as $set) {
            Flashcard::create(['study_set_id' => $set->id, 'term' => 'Secret term', 'definition' => 'Secret def', 'position' => 0]);
            Flashcard::create(['study_set_id' => $set->id, 'term' => 'Term 2', 'definition' => 'Def 2', 'position' => 1]);
        }

        $this->privatePost = Post::create(['user_id' => $this->alice->id, 'body' => 'Alice diary', 'visible_to' => 'just_me']);
        $this->publicPost  = Post::create(['user_id' => $this->alice->id, 'body' => 'Alice public post', 'visible_to' => 'everyone']);
    }

    private function asBob(): static
    {
        return $this->asAppUser($this->bob);
    }

    public function test_bob_cannot_read_alices_private_things(): void
    {
        $this->asBob()->getJson("/api/v1/study-sets/{$this->privateSet->id}")->assertNotFound();
        $this->asBob()->getJson("/api/v1/posts/{$this->privatePost->id}")->assertNotFound();
        $this->asBob()->getJson("/api/v1/study-sets/{$this->privateSet->id}/match-scores")->assertNotFound();
        $this->asBob()->getJson("/api/v1/study-sets/{$this->privateSet->id}/speed-round-scores?seconds=30")->assertNotFound();

        // Alice's profile lists show only her public things.
        $sets = $this->asBob()->getJson("/api/v1/users/{$this->alice->id}/sets")->assertOk()->json('data');
        $this->assertNotContains($this->privateSet->id, collect($sets)->pluck('id')->all());
        $posts = $this->asBob()->getJson("/api/v1/users/{$this->alice->id}/posts")->assertOk()->json('data');
        $this->assertNotContains($this->privatePost->id, collect($posts)->pluck('id')->all());

        // Bob's own lists never contain Alice's sets or posts.
        foreach (['/api/v1/study-sets', '/api/v1/posts', '/api/v1/study-sets/saved', '/api/v1/study-sets/recent'] as $url) {
            $this->assertStringNotContainsString('Alice', $this->asBob()->getJson($url)->assertOk()->getContent(), $url);
        }

        // Search, feed and home don't leak private things.
        foreach (['/api/v1/search?q=Alice', '/api/v1/feed', '/api/v1/home'] as $url) {
            $body = $this->asBob()->getJson($url)->assertOk()->getContent();
            $this->assertStringNotContainsString('Alice private', $body, $url);
            $this->assertStringNotContainsString('Alice diary', $body, $url);
            $this->assertStringNotContainsString('Secret term', $body, $url);
        }
    }

    public function test_quick_quiz_stops_when_a_set_goes_private(): void
    {
        foreach ([3, 4] as $n) {
            Flashcard::create(['study_set_id' => $this->publicSet->id, 'term' => "Term {$n}", 'definition' => "Def {$n}", 'position' => $n]);
        }
        $this->assertSame($this->publicSet->id, $this->asBob()->getJson('/api/v1/home')->json('data.quick_quiz.set.id'));

        // The list of quiz sets is remembered for 10 minutes.
        $this->publicSet->update(['visible_to' => 'just_me']);
        $this->asBob()->getJson('/api/v1/home')->assertOk()->assertJsonPath('data.quick_quiz', null);
    }

    public function test_bob_cannot_change_or_delete_alices_things(): void
    {
        $set = ['title' => 'Hacked', 'visible_to' => 'everyone', 'editable_by' => 'just_me',
            'flashcards' => [['term' => 'a', 'definition' => 'b'], ['term' => 'c', 'definition' => 'd']]];

        $this->asBob()->putJson("/api/v1/study-sets/{$this->publicSet->id}", $set)->assertNotFound();
        $this->asBob()->deleteJson("/api/v1/study-sets/{$this->publicSet->id}")->assertNotFound();
        $this->asBob()->postJson("/api/v1/posts/{$this->publicPost->id}", ['body' => 'Hacked'])->assertNotFound();
        $this->asBob()->deleteJson("/api/v1/posts/{$this->publicPost->id}")->assertNotFound();
        $this->asBob()->postJson("/api/v1/posts/{$this->privatePost->id}/like")->assertNotFound();
        $this->asBob()->postJson("/api/v1/study-sets/{$this->privateSet->id}/bookmark")->assertNotFound();
        $this->asBob()->postJson("/api/v1/study-sets/{$this->privateSet->id}/game-runs", ['mode' => 'match'])->assertNotFound();
        $this->asBob()->postJson('/api/v1/reports', ['type' => 'set', 'id' => $this->privateSet->id, 'reason' => 'spam'])->assertNotFound();

        $this->assertSame('Alice public', $this->publicSet->fresh()->title);
        $this->assertNull($this->publicSet->fresh()->deleted_at);
        $this->assertSame('Alice public post', $this->publicPost->fresh()->body);
        $this->assertNull($this->publicPost->fresh()->deleted_at);
        $this->assertSame(2, $this->publicSet->flashcards()->count());
    }

    public function test_shared_editing_only_when_alice_allows_it(): void
    {
        $this->publicSet->update(['editable_by' => 'everyone']);
        $cards = [['term' => 'a', 'definition' => 'b'], ['term' => 'c', 'definition' => 'd']];

        // Bob may fix cards...
        $this->asBob()->putJson("/api/v1/study-sets/{$this->publicSet->id}", [
            'title' => 'Better title', 'visible_to' => 'just_me', 'editable_by' => 'just_me', 'flashcards' => $cards,
        ])->assertOk();

        // ...but never change who can see or edit it, and never delete it.
        $set = $this->publicSet->fresh();
        $this->assertSame('everyone', $set->visible_to);
        $this->assertSame('everyone', $set->editable_by);
        $this->asBob()->deleteJson("/api/v1/study-sets/{$this->publicSet->id}")->assertNotFound();
    }

    public function test_bob_cannot_study_cards_he_cannot_see(): void
    {
        $privateCard = $this->privateSet->flashcards()->first();

        $this->asBob()->postJson('/api/v1/flashcards/progress', ['results' => [['id' => $privateCard->id, 'known' => true]]]);
        $this->asBob()->postJson("/api/v1/flashcards/{$privateCard->id}/bookmark")->assertNotFound();

        $this->assertSame(0, FlashcardProgress::where('user_id', $this->bob->id)->count());
    }

    public function test_payments_and_notifications_are_private(): void
    {
        $plan = Plan::create(['name' => 'Monthly', 'price' => 2, 'days' => 30, 'is_active' => true]);
        Payment::create(['user_id' => $this->alice->id, 'plan_id' => $plan->id, 'phone' => '615000001',
            'amount' => 2, 'status' => 'paid', 'reference_id' => 'REF-ALICE']);
        UserNotification::create(['user_id' => $this->alice->id, 'type' => 'premium_activated']);

        $this->asBob()->getJson('/api/v1/subscription/payments/REF-ALICE')->assertNotFound();
        $this->asBob()->getJson('/api/v1/subscription/payments/latest')->assertNotFound();
        $this->assertSame([], $this->asBob()->getJson('/api/v1/subscription/history')->json('data.payments'));
        $this->assertSame(0, $this->asBob()->getJson('/api/v1/notifications/unread-count')->json('data.count'));

        $this->asBob()->postJson('/api/v1/notifications/read')->assertOk();
        $this->assertNull(UserNotification::where('user_id', $this->alice->id)->value('read_at'));
    }

    public function test_public_profile_never_shows_email_phone_or_uid(): void
    {
        $this->alice->forceFill(['phone' => '615999888', 'uid' => 'google-uid-alice'])->save();

        foreach (["/api/v1/users/{$this->alice->id}", "/api/v1/study-sets/{$this->publicSet->id}",
            "/api/v1/posts/{$this->publicPost->id}", '/api/v1/feed', '/api/v1/search?q=Alice&type=users'] as $url) {
            $body = $this->asBob()->getJson($url)->assertOk()->getContent();
            $this->assertStringNotContainsString($this->alice->email, $body, $url);
            $this->assertStringNotContainsString('615999888', $body, $url);
            $this->assertStringNotContainsString('google-uid-alice', $body, $url);
        }
    }

    public function test_app_users_cannot_open_nova(): void
    {
        // Not signed in: sent to the login page.
        $this->get('/admin')->assertRedirect();
        $this->getJson('/nova-api/users')->assertStatus(401);

        // An app login token does not open Nova.
        $token = $this->bob->createToken('app')->plainTextToken;
        $this->withHeaders(['Authorization' => "Bearer {$token}"])->getJson('/nova-api/users')->assertStatus(401);

        // Signed in as a normal (non-admin) user: refused.
        $this->actingAs($this->bob)->get('/admin')->assertForbidden();
        $this->actingAs($this->bob)->getJson('/nova-api/users')->assertForbidden();
    }
}
