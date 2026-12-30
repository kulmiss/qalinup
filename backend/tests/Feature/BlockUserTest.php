<?php

namespace Tests\Feature;

use App\Models\DeviceToken;
use App\Models\Flashcard;
use App\Models\FlashcardProgress;
use App\Models\MatchScore;
use App\Models\Post;
use App\Models\SpeedRoundScore;
use App\Models\StudyClass;
use App\Models\StudySet;
use App\Models\StudySetBookmark;
use App\Models\Topic;
use App\Models\User;
use App\Models\UserNotification;
use App\Services\LeaderboardNotifier;
use App\Services\PushService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/**
 * Block a user: Amina blocks Bilal. Neither sees the other's posts, sets,
 * profile, likes or scores. Caasha is not part of it and sees everybody.
 */
class BlockUserTest extends TestCase
{
    use RefreshDatabase;

    private User $amina;
    private User $bilal;
    private User $caasha;

    protected function setUp(): void
    {
        parent::setUp();
        $this->mock(PushService::class)->shouldIgnoreMissing();

        $this->amina  = User::factory()->create(['name' => 'Amina Ali']);
        $this->bilal  = User::factory()->create(['name' => 'Bilal Ali']);
        $this->caasha = User::factory()->create(['name' => 'Caasha Ali']);
    }

    // ------------------------------------------------------------- helpers

    private function api(User $user, string $method, string $path, array $data = []): TestResponse
    {
        return $this->asAppUser($user)->json($method, "/api/v1/{$path}", $data);
    }

    private function block(?User $who = null, ?User $whom = null): void
    {
        $this->api($who ?? $this->amina, 'POST', 'users/' . ($whom ?? $this->bilal)->id . '/block')->assertOk();
    }

    private function set(User $owner, string $title = 'Zebra set', string $visible = 'everyone', string $editable = 'just_me'): StudySet
    {
        $set = StudySet::create(['user_id' => $owner->id, 'title' => $title, 'visible_to' => $visible, 'editable_by' => $editable]);
        foreach (['a', 'b', 'c', 'd'] as $i => $t) {
            Flashcard::create(['study_set_id' => $set->id, 'term' => $t, 'definition' => "def {$t}", 'position' => $i]);
        }

        return $set;
    }

    private function newPost(User $owner, string $body = 'Zebra post', string $visible = 'everyone'): Post
    {
        return Post::create(['user_id' => $owner->id, 'body' => $body, 'visible_to' => $visible]);
    }

    /** Amina and Bilal in both directions: [viewer, author]. */
    private function pairs(): array
    {
        return ['blocker' => [$this->amina, $this->bilal], 'blocked' => [$this->bilal, $this->amina]];
    }

    // --------------------------------------------- block, unblock, the list

    public function test_block_list_and_unblock(): void
    {
        $this->api($this->amina, 'GET', 'blocks')->assertOk()->assertJsonPath('data', []);

        $this->block();
        $this->block(); // again: fine, still one row
        $this->assertDatabaseCount('user_blocks', 1);

        $row = $this->api($this->amina, 'GET', 'blocks')->assertOk()->json('data');
        $this->assertCount(1, $row);
        $this->assertSame([$this->bilal->id, 'Bilal Ali', false], [$row[0]['id'], $row[0]['name'], $row[0]['is_premium']]);
        $this->assertNotEmpty($row[0]['blocked_at']);
        $this->assertArrayNotHasKey('email', $row[0]);

        // Bilal is never told: his own list stays empty.
        $this->assertSame([], $this->api($this->bilal, 'GET', 'blocks')->json('data'));

        // Only Amina can take it back.
        $this->api($this->bilal, 'DELETE', "users/{$this->amina->id}/block")->assertOk();
        $this->assertDatabaseCount('user_blocks', 1);

        $this->api($this->amina, 'DELETE', "users/{$this->bilal->id}/block")->assertOk();
        $this->api($this->amina, 'DELETE', "users/{$this->bilal->id}/block")->assertOk();
        $this->assertDatabaseCount('user_blocks', 0);
        $this->api($this->amina, 'GET', "users/{$this->bilal->id}")->assertOk();
    }

    public function test_the_newest_block_is_first(): void
    {
        $this->block();
        $this->block($this->amina, $this->caasha); // same second: the id decides

        $this->assertSame(
            [$this->caasha->id, $this->bilal->id],
            array_column($this->api($this->amina, 'GET', 'blocks')->json('data'), 'id'),
        );
    }

    public function test_who_cannot_be_blocked(): void
    {
        $admin = User::factory()->create();
        $admin->forceFill(['is_admin' => true])->save();

        $this->api($this->amina, 'POST', "users/{$this->amina->id}/block")->assertStatus(422);
        foreach ([$admin->id, 999999, 0, 'abc'] as $id) {
            $this->api($this->amina, 'POST', "users/{$id}/block")->assertNotFound();
        }
        $this->assertDatabaseCount('user_blocks', 0);
    }

    public function test_login_is_needed(): void
    {
        $this->withHeaders($this->appHeaders());
        $this->getJson('/api/v1/blocks')->assertUnauthorized();
        $this->postJson("/api/v1/users/{$this->bilal->id}/block")->assertUnauthorized();
        $this->deleteJson("/api/v1/users/{$this->bilal->id}/block")->assertUnauthorized();
    }

    public function test_both_can_block_each_other_and_each_block_counts(): void
    {
        $this->block();
        $this->block($this->bilal, $this->amina);

        $this->api($this->amina, 'DELETE', "users/{$this->bilal->id}/block")->assertOk();
        $this->api($this->amina, 'GET', "users/{$this->bilal->id}")->assertNotFound(); // Bilal's block is still there
    }

    public function test_deleting_an_account_removes_its_blocks(): void
    {
        $this->block();
        $this->block($this->caasha, $this->amina);

        $this->api($this->amina, 'DELETE', 'user')->assertOk();
        $this->assertDatabaseCount('user_blocks', 0);
    }

    // ----------------------------------------------------- what disappears

    public function test_profile_sets_and_posts(): void
    {
        foreach ([$this->amina, $this->bilal] as $u) {
            $this->set($u);
            $this->newPost($u);
        }
        $this->block();

        foreach ($this->pairs() as $who => [$viewer, $author]) {
            $this->api($viewer, 'GET', "users/{$author->id}")->assertNotFound();
            $this->assertSame([], $this->api($viewer, 'GET', "users/{$author->id}/sets")->assertOk()->json('data'), $who);
            $this->assertSame([], $this->api($viewer, 'GET', "users/{$author->id}/posts")->assertOk()->json('data'), $who);

            // Your own profile stays complete, and so does everybody's for Caasha.
            foreach ([[$viewer, $viewer], [$this->caasha, $author]] as [$a, $b]) {
                $this->api($a, 'GET', "users/{$b->id}")->assertOk()->assertJsonPath('data.sets_count', 1);
                $this->assertCount(1, $this->api($a, 'GET', "users/{$b->id}/posts")->json('data'));
            }
        }
    }

    public function test_feed_topic_page_and_search(): void
    {
        $topic = Topic::create(['name' => 'Zoology', 'slug' => 'zoology', 'is_active' => true]);
        foreach ([$this->amina, $this->bilal, $this->caasha] as $u) {
            $this->set($u)->topics()->attach($topic->id);
            $this->newPost($u)->topics()->attach($topic->id);
        }
        $this->block();

        $authors = fn (array $items) => collect($items)
            ->map(fn ($i) => ($i['post'] ?? $i['set'])['user_id'])->unique()->sort()->values()->all();

        foreach ($this->pairs() as $who => [$viewer]) {
            $this->assertSame([$this->caasha->id], $authors($this->api($viewer, 'GET', 'feed')->assertOk()->json('data.items')), $who);
            $this->assertSame([$viewer->id, $this->caasha->id], $authors($this->api($viewer, 'GET', 'feed?topic=zoology')->json('data.items')), $who);

            $found = $this->api($viewer, 'GET', 'search?q=zebra')->assertOk()->json('data');
            $this->assertEqualsCanonicalizing([$viewer->id, $this->caasha->id], array_column($found['sets'], 'user_id'), $who);
            $this->assertEqualsCanonicalizing([$viewer->id, $this->caasha->id], array_column($found['posts'], 'user_id'), $who);

            $people = array_column($this->api($viewer, 'GET', 'search?q=ali&type=users')->json('data.users'), 'id');
            $this->assertEqualsCanonicalizing([$viewer->id, $this->caasha->id], $people, $who);
        }

        $this->assertSame([$this->amina->id, $this->bilal->id], $authors($this->api($this->caasha, 'GET', 'feed')->json('data.items')));
    }

    public function test_home_even_when_its_lists_were_cached_before_the_block(): void
    {
        $topic = Topic::create(['name' => 'Zoology', 'slug' => 'zoology', 'is_active' => true]);
        foreach ([$this->amina, $this->bilal] as $u) {
            for ($i = 0; $i < 3; $i++) {
                $this->set($u, "Zebra {$i}")->topics()->attach($topic->id);
            }
        }
        foreach ($this->pairs() as [$viewer, $author]) {
            // Studied it: "jump back in" and "because you like".
            $card = StudySet::where('user_id', $author->id)->first()->flashcards()->first();
            FlashcardProgress::create(['user_id' => $viewer->id, 'flashcard_id' => $card->id, 'status' => 'learning']);
            DB::table('user_topic')->insert(['user_id' => $viewer->id, 'topic_id' => $topic->id]);

            $before = $this->api($viewer, 'GET', 'home')->assertOk()->json('data');
            foreach (['jump_back_in', 'others_studying', 'creators', 'quick_quiz', 'top_topic'] as $section) {
                $this->assertNotEmpty($before[$section], $section);
            }
        }
        $this->block();

        foreach ($this->pairs() as $who => [$viewer, $author]) {
            $home = $this->api($viewer, 'GET', 'home')->assertOk()->json('data');
            foreach (['jump_back_in', 'others_studying', 'popular_sets', 'quick_quiz', 'top_topic'] as $section) {
                $this->assertEmpty($home[$section], "{$who}: {$section}");
            }
            $this->assertNotContains($author->id, array_column($home['creators'], 'id'), $who);
        }
        $this->assertCount(2, $this->api($this->caasha, 'GET', 'home')->json('data.creators'));
    }

    public function test_a_post_by_id_by_link_and_likes(): void
    {
        foreach ($this->pairs() as [$viewer, $author]) {
            $posts[] = [$viewer, $this->newPost($author), $this->newPost($author, 'link only', 'people_with_link')];
        }
        foreach ($posts as [$viewer, , $linked]) {
            $this->api($viewer, 'GET', "posts/{$linked->share_code}")->assertOk(); // had the link before
        }
        $this->block();

        foreach ($posts as [$viewer, $public, $linked]) {
            foreach ([$public, $linked] as $p) {
                $this->api($viewer, 'GET', "posts/{$p->id}")->assertNotFound();
                $this->api($viewer, 'GET', "posts/{$p->share_code}")->assertNotFound();
                $this->api($viewer, 'POST', "posts/{$p->id}/like")->assertNotFound();
            }
            $this->api($this->caasha, 'GET', "posts/{$public->id}")->assertOk();
        }
        $this->assertDatabaseCount('post_likes', 0);
    }

    public function test_a_set_by_id_by_link_saved_recent_and_editing(): void
    {
        $sets = [];
        foreach ($this->pairs() as [$viewer, $author]) {
            $set = $this->set($author, 'Zebra set', 'everyone', 'everyone');
            $sets[] = [$viewer, $set];
            StudySetBookmark::create(['user_id' => $viewer->id, 'study_set_id' => $set->id]);
            FlashcardProgress::forceCreate([
                'user_id' => $viewer->id, 'flashcard_id' => $set->flashcards()->first()->id,
                'status' => 'learning', 'due_at' => now()->subHour(),
            ]);
            $this->assertCount(1, $this->api($viewer, 'GET', 'study-sets/saved')->json('data'));
            $this->assertCount(1, $this->api($viewer, 'GET', 'study-sets/recent')->json('data'));
            $this->assertSame(1, $this->api($viewer, 'GET', 'review')->json('data.due_count'));
        }
        $this->block();

        foreach ($sets as [$viewer, $set]) {
            $this->api($viewer, 'GET', "study-sets/{$set->id}")->assertNotFound();
            $this->api($viewer, 'GET', "study-sets/{$set->share_code}")->assertNotFound();
            $this->api($viewer, 'PUT', "study-sets/{$set->id}", [
                'title' => 'Hacked', 'visible_to' => 'everyone', 'editable_by' => 'everyone',
                'flashcards' => [['term' => 'x', 'definition' => 'y'], ['term' => 'z', 'definition' => 'y']],
            ])->assertNotFound();
            $this->assertFalse($set->isOpenableBy($viewer->id));
            $this->assertCount(0, $this->api($viewer, 'GET', 'study-sets/saved')->json('data'));
            $this->assertCount(0, $this->api($viewer, 'GET', 'study-sets/recent')->json('data'));
            $this->assertSame(0, $this->api($viewer, 'GET', 'review')->json('data.due_count'));
        }

        // Nothing was thrown away: it all comes back.
        $this->api($this->amina, 'DELETE', "users/{$this->bilal->id}/block")->assertOk();
        foreach ($sets as [$viewer, $set]) {
            $this->api($viewer, 'GET', "study-sets/{$set->id}")->assertOk()->assertJsonPath('data.is_saved', true);
            $this->assertSame(1, $this->api($viewer, 'GET', 'review')->json('data.due_count'));
        }
    }

    public function test_old_likes_leave_the_notifications(): void
    {
        $post = $this->newPost($this->amina);
        foreach ([$this->bilal, $this->caasha] as $u) {
            $this->api($u, 'POST', "posts/{$post->id}/like")->assertOk();
        }
        UserNotification::create(['user_id' => $this->amina->id, 'type' => 'reminder', 'title' => 'Study!', 'body' => 'x']);
        UserNotification::where('type', 'achievement')->delete(); // a badge for the first like
        $this->assertSame(3, $this->api($this->amina, 'GET', 'notifications/unread-count')->json('data.count'));

        $this->block();

        $items = $this->api($this->amina, 'GET', 'notifications')->assertOk()->json('data.items');
        $this->assertCount(2, $items); // Caasha's like and the reminder (which has no actor)
        $this->assertNotContains($this->bilal->id, array_column($items, 'actor_id'));
        $this->assertSame(2, $this->api($this->amina, 'GET', 'notifications/unread-count')->json('data.count'));
    }

    // -------------------------------------------------------- leaderboards

    public function test_leaderboards_leave_the_other_one_out(): void
    {
        $set = $this->set($this->caasha);
        foreach ([[$this->bilal, 5000, 300], [$this->caasha, 6000, 200], [$this->amina, 7000, 100]] as [$u, $ms, $points]) {
            MatchScore::forceCreate(['study_set_id' => $set->id, 'user_id' => $u->id, 'time_ms' => $ms, 'plays' => 1]);
            SpeedRoundScore::forceCreate([
                'study_set_id' => $set->id, 'user_id' => $u->id, 'seconds' => 60, 'score' => $points,
                'correct' => 1, 'best_streak' => 1, 'plays' => 1,
            ]);
        }
        $this->block();

        $boards = ["study-sets/{$set->id}/match-scores", "study-sets/{$set->id}/speed-round-scores?seconds=60"];
        foreach ($boards as $url) {
            // Ranks have no hole that gives the block away.
            foreach ([[$this->amina, [$this->caasha->id, $this->amina->id], 2], [$this->bilal, [$this->bilal->id, $this->caasha->id], 1]] as [$viewer, $ids, $myRank]) {
                $board = $this->api($viewer, 'GET', $url)->assertOk()->json();
                $this->assertSame($ids, array_column(array_column($board['scores'], 'user'), 'id'));
                $this->assertSame([1, 2], array_column($board['scores'], 'rank'));
                $this->assertSame([$myRank, 2], [$board['my_rank'], $board['total']]);
            }
            $this->assertSame(3, $this->api($this->caasha, 'GET', $url)->json('total'));
        }
        $this->api($this->amina, 'GET', "study-sets/{$set->id}")
            ->assertJsonPath('data.leaderboards.match', 2)
            ->assertJsonPath('data.leaderboards.speed_round', 2);
    }

    public function test_my_rank_below_the_top_50_skips_the_blocked_player(): void
    {
        $set = $this->set($this->caasha);
        foreach ([$this->bilal, ...User::factory()->count(51)->create()] as $i => $u) {
            MatchScore::forceCreate(['study_set_id' => $set->id, 'user_id' => $u->id, 'time_ms' => 5000 + $i, 'plays' => 1]);
        }
        MatchScore::forceCreate(['study_set_id' => $set->id, 'user_id' => $this->amina->id, 'time_ms' => 9000, 'plays' => 1]);
        $url = "study-sets/{$set->id}/match-scores";

        $this->assertSame(53, $this->api($this->amina, 'GET', $url)->json('my_rank'));
        $this->block();
        $this->assertSame(52, $this->api($this->amina, 'GET', $url)->json('my_rank'));
    }

    public function test_no_push_when_a_blocked_player_beats_you(): void
    {
        $set = $this->set($this->caasha);
        foreach ([$this->amina, $this->caasha] as $u) {
            MatchScore::forceCreate(['study_set_id' => $set->id, 'user_id' => $u->id, 'time_ms' => 9000, 'plays' => 1]);
            SpeedRoundScore::forceCreate([
                'study_set_id' => $set->id, 'user_id' => $u->id, 'seconds' => 60, 'score' => 10,
                'correct' => 1, 'best_streak' => 1, 'plays' => 1,
            ]);
            DeviceToken::forceCreate(['user_id' => $u->id, 'token' => "t{$u->id}", 'platform' => 'android']);
        }
        $this->block();

        $told = [];
        $this->mock(PushService::class)->shouldReceive('toUser')
            ->andReturnUsing(function (int $id) use (&$told) { $told[] = $id; });
        app(LeaderboardNotifier::class)->match($set, $this->bilal->id, null, 5000);
        app(LeaderboardNotifier::class)->speedRound($set, $this->bilal->id, null, 500, 60);

        $this->assertSame([$this->caasha->id, $this->caasha->id], $told);
    }

    public function test_no_push_about_a_set_you_can_no_longer_open(): void
    {
        $set = $this->set($this->bilal, 'Biology');
        foreach ([$this->amina, $this->caasha] as $u) {
            MatchScore::forceCreate(['study_set_id' => $set->id, 'user_id' => $u->id, 'time_ms' => 9000, 'plays' => 1]);
            DeviceToken::forceCreate(['user_id' => $u->id, 'token' => "t{$u->id}", 'platform' => 'android']);
        }
        // The owner keeps it to themselves now; Caasha still has it in a class.
        $set->update(['title' => 'My private notes', 'visible_to' => 'just_me']);
        $class = StudyClass::create(['owner_id' => $this->bilal->id, 'name' => 'Biology']);
        $class->members()->attach($this->caasha->id);
        $class->sets()->attach($set->id);

        $told = [];
        $this->mock(PushService::class)->shouldReceive('toUser')
            ->andReturnUsing(function (int $id) use (&$told) { $told[] = $id; });
        app(LeaderboardNotifier::class)->match($set, $this->bilal->id, null, 5000);

        $this->assertSame([$this->caasha->id], $told);
    }

    // ------------------------------------------------------------- classes

    public function test_a_class_you_are_both_in_keeps_working(): void
    {
        $class = StudyClass::create(['owner_id' => $this->bilal->id, 'name' => 'Biology']);
        $class->members()->attach($this->amina->id);
        $private = $this->set($this->bilal, 'Homework', 'just_me');
        $public  = $this->set($this->bilal, 'Extra', 'everyone', 'everyone');
        $class->sets()->attach([$private->id, $public->id]);
        $this->block();

        // The student still does the homework, the teacher still sees it.
        $this->assertCount(2, $this->api($this->amina, 'GET', "classes/{$class->id}")->assertOk()->json('data.sets'));
        foreach ([$private, $public] as $set) {
            $this->api($this->amina, 'GET', "study-sets/{$set->id}")->assertOk()->assertJsonPath('data.can_edit', false);
            $this->assertTrue($set->isOpenableBy($this->amina->id));
        }
        $this->assertCount(1, $this->api($this->bilal, 'GET', "classes/{$class->id}/progress")->json('data.members'));

        // Only inside the class: not on the profile or in search.
        $this->api($this->amina, 'GET', "users/{$this->bilal->id}")->assertNotFound();
        $this->assertSame([], $this->api($this->amina, 'GET', 'search?q=extra')->json('data.sets'));

        // Leaving closes that door too.
        $this->api($this->amina, 'POST', "classes/{$class->id}/leave")->assertOk();
        $this->api($this->amina, 'GET', "study-sets/{$public->id}")->assertNotFound();
    }

    public function test_joining_a_class_across_a_block(): void
    {
        $mine = StudyClass::create(['owner_id' => $this->amina->id, 'name' => 'Amina class']);
        $his  = StudyClass::create(['owner_id' => $this->bilal->id, 'name' => 'Bilal class']);
        $this->block();

        // Bilal isn't told that he is blocked: same answer as a wrong code.
        $wrong = $this->api($this->bilal, 'POST', 'classes/join', ['code' => 'XXXXXXX']);
        $this->api($this->bilal, 'POST', 'classes/join', ['code' => $mine->join_code])
            ->assertStatus($wrong->status())->assertExactJson($wrong->json());

        // Amina knows whom she blocked.
        $this->api($this->amina, 'POST', 'classes/join', ['code' => $his->join_code])->assertStatus(422);
        $this->assertDatabaseCount('class_members', 0);

        $this->api($this->caasha, 'POST', 'classes/join', ['code' => $mine->join_code])->assertCreated();
        $this->api($this->amina, 'DELETE', "users/{$this->bilal->id}/block")->assertOk();
        $this->api($this->bilal, 'POST', 'classes/join', ['code' => $mine->join_code])->assertCreated();
    }

    // --------------------------------------------------------------- texts

    public function test_messages_are_in_somali_too(): void
    {
        $this->amina->forceFill(['locale' => 'so'])->save();

        foreach ([['POST', $this->bilal], ['DELETE', $this->bilal], ['POST', $this->amina]] as [$method, $whom]) {
            $so = $this->api($this->amina, $method, "users/{$whom->id}/block?lang=so")->json('message');
            $en = $this->api($this->caasha, $method, 'users/' . ($whom->is($this->amina) ? $this->caasha : $whom)->id . '/block?lang=en')->json('message');
            $this->assertNotSame($en, $so);
        }
    }
}
