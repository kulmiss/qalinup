<?php

namespace Tests\Feature;

use App\Models\Config;
use App\Models\Flashcard;
use App\Models\FlashcardProgress;
use App\Models\LinkAccess;
use App\Models\StudyClass;
use App\Models\StudySession;
use App\Models\StudySet;
use App\Models\User;
use App\Services\LeaderboardNotifier;
use App\Services\ReviewScheduler;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Routing\Middleware\ThrottleRequests;
use Illuminate\Support\Facades\DB;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/**
 * Classes: Tom is the teacher, Sara joined, Eve did not.
 */
class ClassesTest extends TestCase
{
    use RefreshDatabase;

    private User $tom;
    private User $sara;
    private User $eve;
    private StudyClass $class;
    private StudySet $private;

    protected function setUp(): void
    {
        parent::setUp();
        $this->mock(LeaderboardNotifier::class)->shouldIgnoreMissing();

        $this->tom  = User::factory()->create(['name' => 'Tom']);
        $this->sara = User::factory()->create(['name' => 'Sara']);
        $this->eve  = User::factory()->create(['name' => 'Eve']);

        $this->class = StudyClass::create(['owner_id' => $this->tom->id, 'name' => 'Biology 9A']);
        $this->class->members()->attach($this->sara->id);
        $this->private = $this->set($this->tom, 'just_me', 'Zebra secrets');
        $this->class->sets()->attach($this->private->id);
    }

    private function set(User $owner, string $visible, string $title = 'Set'): StudySet
    {
        $set = StudySet::create(['user_id' => $owner->id, 'title' => $title, 'visible_to' => $visible, 'editable_by' => 'just_me']);
        foreach (['a', 'b', 'c'] as $i => $t) {
            Flashcard::create(['study_set_id' => $set->id, 'term' => $t, 'definition' => "def {$t}", 'position' => $i]);
        }

        return $set;
    }

    private function api(User $user, string $method, string $path, array $data = []): TestResponse
    {
        return $this->asAppUser($user)->json($method, "/api/v1/{$path}", $data);
    }

    private function canOpen(User $user, StudySet $set): bool
    {
        $byId = $this->api($user, 'GET', "study-sets/{$set->id}")->status() === 200;
        // Both ways of asking must always agree.
        $this->assertSame($byId, (bool) StudySet::find($set->id)?->isOpenableBy($user->id));

        return $byId;
    }

    // ------------------------------------------------------------- create

    public function test_create_and_list(): void
    {
        $data = $this->api($this->eve, 'POST', 'classes', ['name' => '  Maths  '])->assertCreated()->json('data');

        $this->assertSame(['Maths', 'owner', 0, 0], [$data['name'], $data['role'], $data['members_count'], $data['sets_count']]);
        $this->assertMatchesRegularExpression('/^[2-9A-HJKMNP-Z]{7}$/', $data['join_code']);
        $this->assertStringEndsWith("/c/{$data['join_code']}", $data['join_url']);
        $this->assertSame($this->eve->id, $data['owner']['id']);

        // Mine first, then the ones I joined.
        $this->class->members()->attach($this->eve->id);
        $this->api($this->eve, 'GET', 'classes')
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.role', 'owner')
            ->assertJsonPath('data.1.role', 'member')
            ->assertJsonPath('data.1.name', 'Biology 9A')
            ->assertJsonPath('data.1.members_count', 2)
            ->assertJsonPath('data.1.sets_count', 1)
            ->assertJsonMissingPath('data.1.join_code');
    }

    public function test_no_classes_is_an_empty_list(): void
    {
        $this->api($this->eve, 'GET', 'classes')->assertOk()->assertJsonPath('data', []);
    }

    public function test_wrong_names(): void
    {
        foreach ([null, '', '   ', ['x'], str_repeat('a', 61)] as $name) {
            $this->api($this->tom, 'POST', 'classes', ['name' => $name])->assertStatus(422);
            $this->api($this->tom, 'PUT', "classes/{$this->class->id}", ['name' => $name])->assertStatus(422);
        }
        $this->api($this->tom, 'POST', 'classes', ['name' => str_repeat('é', 60)])->assertCreated();
        $this->assertSame('Biology 9A', $this->class->fresh()->name);
    }

    public function test_at_most_ten_classes(): void
    {
        foreach (range(1, 9) as $i) {
            $this->api($this->tom, 'POST', 'classes', ['name' => "C{$i}"])->assertCreated();
        }
        $this->api($this->tom, 'POST', 'classes', ['name' => 'Too many'])->assertStatus(422);

        // A deleted class makes room; joined ones don't count.
        $this->api($this->tom, 'DELETE', "classes/{$this->class->id}")->assertOk();
        $this->api($this->tom, 'POST', 'classes', ['name' => 'Fits'])->assertCreated();
    }

    public function test_login_needed(): void
    {
        $this->withHeaders($this->appHeaders())->getJson('/api/v1/classes')->assertStatus(401);
        $this->withHeaders($this->appHeaders())->postJson('/api/v1/classes/join', ['code' => $this->class->join_code])->assertStatus(401);
    }

    // --------------------------------------------------------------- join

    public function test_join_with_the_code_in_any_spelling(): void
    {
        $code = $this->class->join_code;
        $typed = strtolower(substr($code, 0, 3)) . ' - ' . substr($code, 3) . ' ';

        $this->api($this->eve, 'POST', 'classes/join', ['code' => $typed])
            ->assertCreated()
            ->assertJsonPath('data.id', $this->class->id)
            ->assertJsonPath('data.members_count', 2)
            ->assertJsonMissingPath('data.join_code');

        // Again is fine, and doesn't add them twice.
        $this->api($this->eve, 'POST', 'classes/join', ['code' => $code])->assertOk()->assertJsonPath('data.members_count', 2);
    }

    public function test_codes_that_do_not_work(): void
    {
        foreach (['ZZZZZZZ' => 404, '' => 422, '%%%' => 404, '!!!' => 404] as $code => $status) {
            $this->api($this->eve, 'POST', 'classes/join', ['code' => (string) $code])->assertStatus($status);
        }
        $this->api($this->eve, 'POST', 'classes/join', ['code' => ['x']])->assertStatus(422);
        $this->api($this->eve, 'POST', 'classes/join', ['code' => str_repeat('A', 5000)])->assertStatus(422);
        $this->api($this->eve, 'POST', 'classes/join')->assertStatus(422);
        $this->api($this->tom, 'POST', 'classes/join', ['code' => $this->class->join_code])->assertStatus(422); // own class
        $this->assertSame(1, $this->class->members()->count());
    }

    public function test_a_deleted_class_cannot_be_joined(): void
    {
        $this->class->delete();
        $this->api($this->eve, 'POST', 'classes/join', ['code' => $this->class->join_code])->assertNotFound();
    }

    public function test_guessing_codes_is_slowed_down(): void
    {
        for ($i = 0; $i < 10; $i++) {
            $this->api($this->eve, 'POST', 'classes/join', ['code' => "GUESS{$i}"])->assertNotFound();
        }
        $this->api($this->eve, 'POST', 'classes/join', ['code' => $this->class->join_code])->assertStatus(429);
        $this->api($this->eve, 'GET', 'classes')->assertOk(); // the rest still works
    }

    public function test_a_full_class(): void
    {
        $ids = User::factory()->count(199)->create()->pluck('id');
        DB::table('class_members')->insert($ids->map(fn ($id) => ['class_id' => $this->class->id, 'user_id' => $id])->all());

        $this->api($this->eve, 'POST', 'classes/join', ['code' => $this->class->join_code])->assertStatus(422);
        $this->api($this->sara, 'POST', 'classes/join', ['code' => $this->class->join_code])->assertOk(); // already in

        $this->class->members()->detach($ids->first());
        $this->api($this->eve, 'POST', 'classes/join', ['code' => $this->class->join_code])->assertCreated();
    }

    public function test_a_new_code_stops_the_old_one(): void
    {
        $old = $this->class->join_code;
        $new = $this->api($this->tom, 'POST', "classes/{$this->class->id}/code/reset")->assertOk()->json('data.join_code');

        $this->assertNotSame($old, $new);
        $this->api($this->eve, 'POST', 'classes/join', ['code' => $old])->assertNotFound();
        $this->assertTrue($this->canOpen($this->sara, $this->private)); // who is in stays in
        $this->api($this->eve, 'POST', 'classes/join', ['code' => $new])->assertCreated();
    }

    // -------------------------------------------------------- who may what

    public function test_other_people_see_nothing_and_change_nothing(): void
    {
        $this->withoutMiddleware(ThrottleRequests::class);
        $id = $this->class->id;
        $ownerOnly = [
            ['PUT', "classes/{$id}", ['name' => 'Hacked']],
            ['DELETE', "classes/{$id}", []],
            ['POST', "classes/{$id}/code/reset", []],
            ['POST', "classes/{$id}/sets", ['study_set_id' => $this->set($this->eve, 'everyone')->id]],
            ['DELETE', "classes/{$id}/sets/{$this->private->id}", []],
            ['DELETE', "classes/{$id}/members/{$this->sara->id}", []],
            ['GET', "classes/{$id}/progress", []],
        ];
        foreach ([$this->eve, $this->sara] as $user) {
            foreach ($ownerOnly as [$method, $path, $data]) {
                $this->assertSame(404, $this->api($user, $method, $path, $data)->status(), "{$user->name} {$method} {$path}");
            }
        }
        $this->api($this->eve, 'GET', "classes/{$id}")->assertNotFound();
        $this->api($this->eve, 'POST', "classes/{$id}/leave")->assertNotFound();
        $this->api($this->tom, 'GET', 'classes/999999')->assertNotFound();

        $class = $this->class->fresh();
        $this->assertSame(['Biology 9A', $this->class->join_code], [$class->name, $class->join_code]);
        $this->assertSame([1, 1], [$class->members()->count(), $class->sets()->count()]);
    }

    public function test_members_and_the_owner_see_the_class(): void
    {
        $this->api($this->sara, 'GET', "classes/{$this->class->id}")
            ->assertOk()
            ->assertJsonPath('data.role', 'member')
            ->assertJsonMissingPath('data.join_code')
            ->assertJsonMissingPath('data.join_url')
            ->assertJsonPath('data.sets.0.title', 'Zebra secrets')
            ->assertJsonPath('data.sets.0.flashcards_count', 3)
            ->assertJsonPath('data.sets.0.studied_count', 0)
            ->assertJsonPath('data.sets.0.is_mine', false)
            ->assertJsonPath('data.sets.0.user.name', 'Tom')
            ->assertJsonMissingPath('data.sets.0.user.email')
            ->assertJsonMissingPath('data.sets.0.pivot');

        $this->api($this->tom, 'GET', "classes/{$this->class->id}")
            ->assertJsonPath('data.role', 'owner')
            ->assertJsonPath('data.join_code', $this->class->join_code)
            ->assertJsonPath('data.sets.0.is_mine', true);
    }

    public function test_rename(): void
    {
        $this->api($this->tom, 'PUT', "classes/{$this->class->id}", ['name' => 'Biology 9B'])
            ->assertOk()->assertJsonPath('data.name', 'Biology 9B')->assertJsonPath('data.sets_count', 1);
    }

    // -------------------------------------------------- access to the sets

    public function test_a_private_set_opens_for_the_class_and_nobody_else(): void
    {
        $this->assertTrue($this->canOpen($this->tom, $this->private));
        $this->assertTrue($this->canOpen($this->sara, $this->private));
        $this->assertFalse($this->canOpen($this->eve, $this->private));

        $other = $this->set($this->tom, 'just_me'); // not in the class
        $this->assertFalse($this->canOpen($this->sara, $other));
    }

    public function test_members_can_study_it_everywhere(): void
    {
        $id = $this->private->id;
        $cards = $this->private->flashcards->pluck('id');

        $this->api($this->sara, 'POST', "study-sets/{$id}/bookmark")->assertSuccessful();
        $this->api($this->sara, 'POST', "flashcards/{$cards[0]}/bookmark")->assertSuccessful();
        $this->api($this->sara, 'POST', 'flashcards/progress', ['results' => [['id' => $cards[0], 'known' => false]]])->assertSuccessful();
        $this->api($this->sara, 'POST', 'study-sessions', [
            'study_set_id' => $id, 'mode' => 'flashcards', 'cards_count' => 3, 'duration_seconds' => 60,
            'local_date' => now()->toDateString(), 'local_hour' => 12,
        ])->assertSuccessful();
        $this->api($this->sara, 'POST', "study-sets/{$id}/game-runs", ['mode' => 'match'])->assertCreated();
        $this->api($this->sara, 'GET', "study-sets/{$id}/match-scores")->assertOk();
        $this->api($this->sara, 'GET', "study-sets/{$id}/speed-round-scores?seconds=60")->assertOk();
        $this->api($this->sara, 'GET', 'study-sets/saved')->assertJsonPath('data.0.id', $id);
        $this->api($this->sara, 'GET', 'study-sets/recent')->assertJsonPath('data.0.id', $id);

        FlashcardProgress::where('user_id', $this->sara->id)->update(['due_at' => now()->subHour()]);
        $this->assertSame(1, app(ReviewScheduler::class)->dueCount($this->sara->id));

        // Out of the class: all of it is closed again, nothing breaks.
        $this->api($this->tom, 'DELETE', "classes/{$this->class->id}/members/{$this->sara->id}")->assertOk();
        $this->assertFalse($this->canOpen($this->sara, $this->private));
        $this->api($this->sara, 'GET', 'study-sets/saved')->assertJsonPath('data', []);
        $this->api($this->sara, 'GET', 'study-sets/recent')->assertJsonPath('data', []);
        $this->api($this->sara, 'POST', "study-sets/{$id}/game-runs", ['mode' => 'match'])->assertNotFound();
        $this->api($this->sara, 'GET', "study-sets/{$id}/match-scores")->assertNotFound();
        $this->api($this->sara, 'GET', 'home')->assertOk();
        $this->assertSame(0, app(ReviewScheduler::class)->dueCount($this->sara->id));
    }

    public function test_every_way_out_closes_the_set(): void
    {
        $back = fn () => $this->class->members()->syncWithoutDetaching([$this->sara->id]);

        $this->api($this->sara, 'POST', "classes/{$this->class->id}/leave")->assertOk();
        $this->assertFalse($this->canOpen($this->sara, $this->private));
        $this->api($this->sara, 'GET', "classes/{$this->class->id}")->assertNotFound();

        $back();
        $this->assertTrue($this->canOpen($this->sara, $this->private));
        $this->api($this->tom, 'DELETE', "classes/{$this->class->id}/sets/{$this->private->id}")
            ->assertOk()->assertJsonPath('data.sets_count', 0);
        $this->assertFalse($this->canOpen($this->sara, $this->private));

        $this->class->sets()->attach($this->private->id);
        $this->assertTrue($this->canOpen($this->sara, $this->private));
        $this->api($this->tom, 'DELETE', "classes/{$this->class->id}")->assertOk();
        $this->assertFalse($this->canOpen($this->sara, $this->private));
        $this->assertTrue($this->canOpen($this->tom, $this->private)); // still the teacher's own
        $this->api($this->sara, 'GET', 'classes')->assertJsonPath('data', []);
    }

    public function test_two_classes_with_the_same_set(): void
    {
        $second = StudyClass::create(['owner_id' => $this->tom->id, 'name' => 'Second']);
        $second->members()->attach($this->sara->id);
        $second->sets()->attach($this->private->id);

        $this->class->members()->detach($this->sara->id);
        $this->assertTrue($this->canOpen($this->sara, $this->private)); // still in the other one
        $this->api($this->sara, 'GET', 'study-sets/recent')->assertOk();
        $second->members()->detach($this->sara->id);
        $this->assertFalse($this->canOpen($this->sara, $this->private));
    }

    public function test_search_feed_profile_and_share_page_never_show_a_private_class_set(): void
    {
        foreach ([$this->sara, $this->eve] as $user) {
            foreach (['search?q=zebra', 'home', 'feed', "users/{$this->tom->id}", "users/{$this->tom->id}/sets"] as $path) {
                $response = $this->api($user, 'GET', $path)->assertOk();
                $this->assertStringNotContainsString('Zebra secrets', $response->getContent(), "{$user->name}: {$path}");
            }
            $this->api($user, 'GET', "study-sets/{$this->private->share_code}")->assertNotFound();
        }
        $this->get("/s/{$this->private->share_code}")->assertNotFound();
        $this->get("/s/{$this->private->id}")->assertNotFound();
    }

    public function test_students_never_edit_the_teachers_cards(): void
    {
        $this->private->update(['editable_by' => 'everyone']);
        $change = ['title' => 'x', 'visible_to' => 'everyone', 'editable_by' => 'everyone',
            'flashcards' => [['term' => 'x', 'definition' => 'x'], ['term' => 'y', 'definition' => 'y']]];

        $this->api($this->sara, 'GET', "study-sets/{$this->private->id}")->assertJsonPath('data.can_edit', false);
        $this->api($this->sara, 'PUT', "study-sets/{$this->private->id}", $change)->assertNotFound();
        $this->api($this->sara, 'DELETE', "study-sets/{$this->private->id}")->assertNotFound();
        $this->assertSame('Zebra secrets', $this->private->fresh()->title);

        // A public set everybody may edit stays that way.
        $this->private->update(['visible_to' => 'everyone']);
        $this->api($this->sara, 'GET', "study-sets/{$this->private->id}")->assertJsonPath('data.can_edit', true);
    }

    // -------------------------------------------------------- adding sets

    public function test_which_sets_can_be_added(): void
    {
        $add = fn ($id) => $this->api($this->tom, 'POST', "classes/{$this->class->id}/sets", ['study_set_id' => $id]);

        $add($this->set($this->tom, 'people_with_link')->id)->assertOk()->assertJsonPath('data.sets_count', 2);
        $add($this->set($this->eve, 'everyone')->id)->assertOk()->assertJsonPath('data.sets_count', 3);
        $add($this->private->id)->assertOk()->assertJsonPath('data.sets_count', 3); // already there

        $add($this->set($this->eve, 'just_me')->id)->assertNotFound();
        $link = $this->set($this->eve, 'people_with_link');
        $add($link->id)->assertNotFound(); // never opened with its link
        $link->rememberLinkAccess($this->tom->id);
        $add($link->id)->assertOk();
        $this->assertTrue($this->canOpen($this->sara, $link));

        $gone = $this->set($this->tom, 'everyone');
        $gone->delete();
        $add($gone->id)->assertNotFound();
        $add(999999)->assertNotFound();
        foreach ([null, 'abc', ['x'], -1, 1.5] as $bad) {
            $add($bad)->assertStatus(422);
        }
    }

    public function test_someone_elses_set_closes_when_they_make_it_private(): void
    {
        $eves = $this->set($this->eve, 'everyone', 'Eve set');
        $this->class->sets()->attach($eves->id);
        $this->assertTrue($this->canOpen($this->sara, $eves));

        $eves->update(['visible_to' => 'just_me']);

        $this->assertFalse($this->canOpen($this->sara, $eves));
        $this->assertFalse($this->canOpen($this->tom, $eves));
        $this->api($this->sara, 'GET', "classes/{$this->class->id}")
            ->assertJsonCount(1, 'data.sets')->assertJsonPath('data.sets_count', 1);
        $this->api($this->tom, 'GET', "classes/{$this->class->id}/progress")->assertJsonCount(1, 'data.sets');
    }

    public function test_a_student_cannot_pass_on_the_teachers_private_set(): void
    {
        $saras = StudyClass::create(['owner_id' => $this->sara->id, 'name' => 'Sara class']);
        $saras->members()->attach($this->eve->id);

        $this->api($this->sara, 'POST', "classes/{$saras->id}/sets", ['study_set_id' => $this->private->id])->assertNotFound();

        // Even if the row was there, it opens nothing.
        $saras->sets()->attach($this->private->id);
        $this->assertFalse($this->canOpen($this->eve, $this->private));
    }

    public function test_at_most_a_hundred_sets(): void
    {
        $ids = [];
        for ($i = 0; $i < 99; $i++) {
            $ids[] = StudySet::create(['user_id' => $this->tom->id, 'title' => "S{$i}", 'visible_to' => 'just_me'])->id;
        }
        $this->class->sets()->attach($ids);

        $new = $this->set($this->tom, 'just_me')->id;
        $this->api($this->tom, 'POST', "classes/{$this->class->id}/sets", ['study_set_id' => $new])->assertStatus(422);
        $this->api($this->tom, 'POST', "classes/{$this->class->id}/sets", ['study_set_id' => $ids[0]])->assertOk();
    }

    public function test_a_deleted_set_disappears_from_the_class(): void
    {
        $this->api($this->tom, 'DELETE', "study-sets/{$this->private->id}")->assertOk();

        $this->api($this->sara, 'GET', "classes/{$this->class->id}")
            ->assertOk()->assertJsonPath('data.sets', [])->assertJsonPath('data.sets_count', 0);
        $this->api($this->tom, 'GET', "classes/{$this->class->id}/progress")->assertOk()->assertJsonPath('data.sets', []);
        $this->assertFalse($this->canOpen($this->sara, $this->private));
    }

    // -------------------------------------------------- leave and remove

    public function test_leave_and_remove(): void
    {
        $this->api($this->tom, 'POST', "classes/{$this->class->id}/leave")->assertStatus(422); // the owner

        $this->api($this->tom, 'DELETE', "classes/{$this->class->id}/members/{$this->eve->id}")
            ->assertOk()->assertJsonPath('data.members_count', 1); // not in it: nothing happens
        $this->api($this->tom, 'DELETE', "classes/{$this->class->id}/members/{$this->sara->id}")
            ->assertOk()->assertJsonPath('data.members_count', 0);

        $this->api($this->sara, 'POST', 'classes/join', ['code' => $this->class->join_code])->assertCreated();
    }

    // ----------------------------------------------------------- progress

    public function test_the_progress_numbers(): void
    {
        $second = $this->set($this->tom, 'everyone', 'Second');
        $this->class->sets()->attach($second->id);
        $this->class->members()->attach($this->eve->id);
        [$a, $b, $c] = $this->private->flashcards->pluck('id')->all();

        $this->travelTo('2026-12-20 10:00:00');
        $this->studied($this->sara, $this->private, 3);
        $this->travelTo('2026-12-21 10:00:00');
        $this->studied($this->sara, $this->private, 5);
        $this->card($this->sara, $a, 'mastered');
        $this->card($this->sara, $b, 'mastered');
        $this->card($this->sara, $c, 'learning');
        $this->travelTo('2026-12-22 08:30:00');
        $this->card($this->sara, $second->flashcards->first()->id, 'learning');
        // Not this class's business:
        $this->studied($this->sara, $this->set($this->sara, 'just_me'), 9);
        $this->studied($this->tom, $this->private, 9);
        $this->studied(User::factory()->create(), $second, 9);

        $data = $this->api($this->tom, 'GET', "classes/{$this->class->id}/progress")->assertOk()->json('data');

        $this->assertSame([[$second->id, 3], [$this->private->id, 3]], array_map(fn ($s) => [$s['id'], $s['cards_count']], $data['sets']));
        $this->assertSame(['Eve', 'Sara'], array_column($data['members'], 'name'));
        $this->assertSame([], $data['members'][0]['sets']); // never studied, still listed
        $this->assertSame([
            ['study_set_id' => $second->id, 'sessions' => 0, 'cards_studied' => 0, 'mastered' => 0, 'learning' => 1, 'last_studied_at' => '2026-12-22T08:30:00Z'],
            ['study_set_id' => $this->private->id, 'sessions' => 2, 'cards_studied' => 8, 'mastered' => 2, 'learning' => 1, 'last_studied_at' => '2026-12-21T10:00:00Z'],
        ], $data['members'][1]['sets']);
        $this->assertArrayNotHasKey('email', $data['members'][1]);
    }

    public function test_progress_of_an_empty_class(): void
    {
        $empty = StudyClass::create(['owner_id' => $this->tom->id, 'name' => 'Empty']);

        $this->api($this->tom, 'GET', "classes/{$empty->id}/progress")
            ->assertOk()->assertJsonPath('data.sets', [])->assertJsonPath('data.members', []);
    }

    public function test_progress_needs_the_same_few_queries_for_a_big_class(): void
    {
        $count = function () {
            DB::enableQueryLog();
            DB::flushQueryLog();
            $this->api($this->tom, 'GET', "classes/{$this->class->id}/progress")->assertOk();

            return count(DB::getQueryLog());
        };
        $small = $count();

        foreach (User::factory()->count(30)->create() as $u) {
            $this->class->members()->attach($u->id);
            $this->studied($u, $this->private, 1);
        }
        $this->assertSame($small, $count());
    }

    private function studied(User $user, StudySet $set, int $cards): void
    {
        StudySession::create(['user_id' => $user->id, 'study_set_id' => $set->id, 'set_owner_id' => $set->user_id,
            'mode' => 'flashcards', 'cards_count' => $cards, 'duration_seconds' => 10,
            'local_date' => now()->toDateString(), 'local_hour' => 10, 'weekday' => 1]);
    }

    private function card(User $user, int $card, string $status): void
    {
        (new FlashcardProgress)->forceFill(['user_id' => $user->id, 'flashcard_id' => $card, 'status' => $status])->save();
    }

    // -------------------------------------------------------------- other

    public function test_deleting_the_students_account(): void
    {
        $this->api($this->sara, 'DELETE', 'user')->assertSuccessful();

        $this->assertSame(0, DB::table('class_members')->count());
        $this->api($this->tom, 'GET', "classes/{$this->class->id}")->assertJsonPath('data.members_count', 0);
    }

    public function test_deleting_the_teachers_account(): void
    {
        $eves = $this->set($this->eve, 'everyone');
        $this->class->sets()->attach($eves->id, ['added_by' => $this->tom->id]);

        $this->api($this->tom, 'DELETE', 'user')->assertSuccessful();

        $this->assertSame([0, 0, 0], [StudyClass::withTrashed()->count(), DB::table('class_members')->count(), DB::table('class_sets')->count()]);
        $this->assertNotNull($eves->fresh()); // other people's sets stay
        $this->api($this->sara, 'GET', 'classes')->assertOk()->assertJsonPath('data', []);
    }

    public function test_sets_turned_off_in_nova(): void
    {
        Config::updateOrCreate(['key' => 'sets_enabled'], ['value' => '0']);

        $this->api($this->sara, 'GET', "classes/{$this->class->id}")->assertOk()->assertJsonPath('data.sets', []);
    }

    public function test_link_only_sets_do_not_remember_a_class_visit(): void
    {
        $link = $this->set($this->tom, 'people_with_link');
        $this->class->sets()->attach($link->id);
        $this->assertTrue($this->canOpen($this->sara, $link));

        $this->assertSame(0, LinkAccess::count());
        $this->class->members()->detach($this->sara->id);
        $this->assertFalse($this->canOpen($this->sara, $link));
    }

    public function test_the_invitation_page_does_not_tell_if_a_code_is_right(): void
    {
        $right = $this->get('/c/' . strtolower($this->class->join_code))->assertOk()->assertSee($this->class->join_code);
        $wrong = $this->get('/c/ZZZZZZZ')->assertOk()->assertSee('ZZZZZZZ');

        $right->assertDontSee('Biology 9A');
        $this->assertSame(
            str_replace($this->class->join_code, '#', $right->getContent()),
            str_replace('ZZZZZZZ', '#', $wrong->getContent()),
        );
        $this->get('/c/' . str_repeat('A', 17))->assertNotFound();
        $this->get('/c/ZZZZZZZ?lang=so')->assertSee('Koodhka fasalka');
    }

    public function test_the_nova_page(): void
    {
        $admin = User::factory()->create()->forceFill(['is_admin' => 1]);
        $admin->save();

        $this->actingAs($admin)->getJson('/nova-api/classes')
            ->assertOk()->assertJsonPath('resources.0.id.value', $this->class->id);
        foreach (['users?viaResource=classes&viaRelationship=members', 'study-sets?viaResource=classes&viaRelationship=sets'] as $list) {
            $this->actingAs($admin)->getJson("/nova-api/{$list}&viaResourceId={$this->class->id}&relationshipType=belongsToMany")
                ->assertOk()->assertJsonCount(1, 'resources');
        }
        $this->actingAs($admin)->getJson("/nova-api/classes/{$this->class->id}")->assertOk();
        $this->actingAs($admin)->deleteJson("/nova-api/classes?resources[]={$this->class->id}")->assertOk();
        $this->assertSoftDeleted($this->class);
        $this->assertFalse($this->canOpen($this->sara, $this->private));
    }

    public function test_messages_in_somali(): void
    {
        $this->asAppUser($this->eve)->withHeaders(['X-App-Locale' => 'so'])
            ->postJson('/api/v1/classes/join', ['code' => 'ZZZZZZZ'])
            ->assertJsonPath('message', 'Fasal koodhkan leh ma jiro. La hubi macallinkaaga.');
    }
}
