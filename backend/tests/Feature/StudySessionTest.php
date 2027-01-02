<?php

namespace Tests\Feature;

use App\Models\Flashcard;
use App\Models\FlashcardProgress;
use App\Models\StudySession;
use App\Models\StudySet;
use App\Models\User;
use App\Services\AchievementService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;
use Tests\TestCase;

/** Saving study sessions: from old apps, and later from offline phones. */
class StudySessionTest extends TestCase
{
    use RefreshDatabase;

    private User $me;
    private StudySet $set;

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo(Carbon::parse('2026-12-20 10:00:00'));
        $this->me  = User::factory()->create();
        $this->set = StudySet::create(['user_id' => User::factory()->create()->id, 'title' => 'Biology', 'visible_to' => 'everyone']);
    }

    /** What an app version from before this feature sends. */
    private function body(array $extra = []): array
    {
        return $extra + [
            'study_set_id' => $this->set->id, 'cards_count' => 10, 'duration_seconds' => 60,
            'local_date' => '2026-12-20', 'local_hour' => 13, 'mode' => 'flashcards',
        ];
    }

    private function send(array $extra = [], ?User $as = null)
    {
        return $this->asAppUser($as ?? $this->me)->postJson('/api/v1/study-sessions', $this->body($extra));
    }

    public function test_old_apps_work_as_before(): void
    {
        $this->send()->assertCreated();
        $row = StudySession::sole();
        $this->assertNull($row->client_id);
        $this->assertTrue($row->created_at->equalTo(now()));

        // Same set and mode within 20 seconds: ignored.
        $this->travel(10)->seconds();
        $this->send()->assertOk()->assertJsonPath('data.duplicate', true);
        $this->send(['mode' => 'match'])->assertCreated();
        $this->travel(21)->seconds();
        $this->send()->assertCreated();
        $this->assertSame(3, StudySession::count());

        // The date must be close to the server's.
        $this->send(['local_date' => '2026-12-21', 'mode' => 'test'])->assertCreated();
        $this->send(['local_date' => '2026-12-17'])->assertStatus(422);
        $this->send(['local_date' => '2026-12-23'])->assertStatus(422);
    }

    /** The app was left open overnight, or the phone's clock was corrected. */
    public function test_a_very_long_or_negative_time_does_not_lose_the_session(): void
    {
        foreach ([[90_000, 86_400, 'flashcards'], [-40, 0, 'test'], [null, 0, 'match']] as [$sent, $saved, $mode]) {
            $this->send(['duration_seconds' => $sent, 'mode' => $mode])->assertCreated();
            $this->assertSame($saved, (int) StudySession::where('mode', $mode)->sole()->duration_seconds);
        }
        $this->send(['duration_seconds' => 'long'])->assertStatus(422);
    }

    public function test_the_same_client_id_is_saved_once(): void
    {
        $id = (string) Str::uuid();

        $this->send(['client_id' => $id])->assertCreated();
        $this->send(['client_id' => $id])->assertOk()->assertJsonPath('status', true);
        $this->send(['client_id' => strtoupper($id)])->assertOk();
        $this->assertSame(1, StudySession::count());

        // Even when the set is gone by the time it is sent again.
        $this->set->delete();
        $this->send(['client_id' => $id])->assertOk();
        $this->assertSame(1, StudySession::count());
    }

    public function test_another_user_can_use_the_same_client_id(): void
    {
        $id = (string) Str::uuid();

        $this->send(['client_id' => $id])->assertCreated();
        $this->send(['client_id' => $id], User::factory()->create())->assertCreated();
        $this->assertSame(2, StudySession::count());
    }

    public function test_different_sessions_within_20_seconds_both_count_with_client_ids(): void
    {
        $this->send(['client_id' => (string) Str::uuid()])->assertCreated();
        $this->send(['client_id' => (string) Str::uuid()])->assertCreated();
        $this->assertSame(2, StudySession::count());
    }

    public function test_an_offline_session_counts_for_the_day_it_was_studied(): void
    {
        $day = fn (string $date) => ['client_id' => (string) Str::uuid(), 'local_date' => $date, 'studied_at' => "{$date}T18:00:00+03:00"];

        $this->send()->assertCreated(); // today
        $this->send($day('2026-12-19'))->assertCreated();
        $this->send($day('2026-12-18'))->assertCreated();
        $this->send($day('2026-12-17'))->assertCreated(); // 3 days late

        // 18:00 in Somalia (+03:00) = 15:00 on the server.
        $this->assertSame('2026-12-17', StudySession::where('created_at', '2026-12-17 15:00:00')->sole()->local_date->toDateString());
        $this->asAppUser($this->me)->getJson('/api/v1/home')->assertJsonPath('data.streak', 4);
        $this->assertSame(4, app(AchievementService::class)->metric($this->me->id, 'study_streak'));
    }

    public function test_too_old_or_future_sessions_are_refused_with_a_clear_message(): void
    {
        $this->send(['studied_at' => '2026-12-12T10:00:00Z', 'local_date' => '2026-12-12'])
            ->assertStatus(422)->assertJsonPath('message', 'This study session is too old to save.');
        $this->send(['studied_at' => '2026-12-20T12:00:00Z'])
            ->assertStatus(422)->assertJsonPath('message', "The study time is in the future. Check your phone's date and time.");
        $this->assertSame(0, StudySession::count());

        // Just inside the 7 days; and a phone clock 2 minutes ahead = now.
        $this->send(['studied_at' => '2026-12-13T10:00:01Z', 'local_date' => '2026-12-13'])->assertCreated();
        $this->send(['studied_at' => '2026-12-20T10:02:00Z'])->assertCreated();
        $this->assertTrue(StudySession::latest('id')->first()->created_at->equalTo(now()));
    }

    public function test_the_local_date_must_fit_the_study_time(): void
    {
        $this->send(['studied_at' => '2026-12-17T10:00:00Z', 'local_date' => '2026-12-20'])
            ->assertStatus(422)->assertJsonPath('message', 'Invalid date');
        $this->send(['studied_at' => '2026-12-17T22:00:00Z', 'local_date' => '2026-12-18'])->assertCreated();
    }

    public function test_offline_without_a_client_id_still_ignores_quick_repeats(): void
    {
        $offline = ['studied_at' => '2026-12-19T10:00:00Z', 'local_date' => '2026-12-19'];

        $this->send()->assertCreated(); // one from now must not count as a repeat
        $this->send($offline)->assertCreated();
        $this->send($offline)->assertOk()->assertJsonPath('data.duplicate', true);
        $this->assertSame(2, StudySession::count());
    }

    public function test_wrong_types_are_refused(): void
    {
        foreach ([
            ['client_id' => 'not-a-uuid'], ['client_id' => ['x']], ['client_id' => 5], ['client_id' => str_repeat('a', 9000)],
            ['studied_at' => 'yesterday-ish'], ['studied_at' => ['x']], ['studied_at' => 12],
        ] as $bad) {
            $this->send($bad)->assertStatus(422);
        }
        $this->assertSame(0, StudySession::count());
    }

    public function test_a_private_set_of_someone_else_is_refused(): void
    {
        $this->set->update(['visible_to' => 'just_me']);
        $this->send(['client_id' => (string) Str::uuid()])->assertNotFound();
    }

    public function test_answers_from_before_a_reset_dont_come_back(): void
    {
        $card = Flashcard::create(['study_set_id' => $this->set->id, 'term' => 'a', 'definition' => 'b']);
        $answer = fn (string $at) => $this->asAppUser($this->me)->postJson('/api/v1/flashcards/progress', [
            'results' => [['id' => $card->id, 'known' => true]], 'answered_at' => $at,
        ])->assertOk();

        $this->asAppUser($this->me)->deleteJson("/api/v1/study-sets/{$this->set->id}/progress")->assertOk();
        $answer('2026-12-20T09:00:00Z'); // studied offline before the reset
        $this->assertSame(0, FlashcardProgress::count());

        $this->travel(1)->hours();
        $answer('2026-12-20T10:30:00Z'); // studied after it
        $this->assertSame(1, FlashcardProgress::count());
    }
}
