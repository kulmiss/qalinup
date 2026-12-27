<?php

namespace Tests\Feature;

use App\Models\Config;
use App\Models\Flashcard;
use App\Models\FlashcardProgress;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\TestCase;

/** Smart review: when cards come back, and which ones GET /review shows. */
class ReviewTest extends TestCase
{
    use RefreshDatabase;

    private User $me;
    private User $other;

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo(Carbon::parse('2026-12-20 10:00:00'));
        $this->me    = User::factory()->create();
        $this->other = User::factory()->create();
    }

    private function set(User $owner, string $visibleTo = 'everyone', int $cards = 1): StudySet
    {
        $set = StudySet::create(['user_id' => $owner->id, 'title' => 'Biology', 'visible_to' => $visibleTo]);
        for ($i = 0; $i < $cards; $i++) {
            Flashcard::create(['study_set_id' => $set->id, 'term' => "t{$i}", 'definition' => "d{$i}", 'position' => $i]);
        }

        return $set;
    }

    private function answer(int $cardId, bool $known, array $extra = [])
    {
        return $this->asAppUser($this->me)
            ->postJson('/api/v1/flashcards/progress', ['results' => [['id' => $cardId, 'known' => $known]]] + $extra);
    }

    private function row(int $cardId): FlashcardProgress
    {
        return FlashcardProgress::where(['user_id' => $this->me->id, 'flashcard_id' => $cardId])->firstOrFail();
    }

    private function review(string $query = '')
    {
        return $this->asAppUser($this->me)->getJson("/api/v1/review{$query}")->assertOk();
    }

    /** Makes a card due $minutesAgo minutes ago. */
    private function makeDue(Flashcard $card, int $minutesAgo = 1): void
    {
        FlashcardProgress::updateOrCreate(['user_id' => $this->me->id, 'flashcard_id' => $card->id], ['status' => 'learning'])
            ->forceFill(['due_at' => now()->subMinutes($minutesAgo)])->save();
    }

    public function test_intervals_grow_1_3_8_20_days_when_known_on_time(): void
    {
        $card = $this->set($this->me)->flashcards()->first()->id;

        foreach ([1 => 1, 2 => 3, 3 => 8, 4 => 20] as $reps => $days) {
            $this->answer($card, true)->assertOk();
            $row = $this->row($card);
            $this->assertSame($days, $row->interval_days);
            $this->assertSame($reps, $row->reps);
            $this->assertSame('mastered', $row->status);
            $this->assertTrue($row->due_at->equalTo(now()->addDays($days)), "due in {$days} days");
            $this->travelTo($row->due_at);
        }
    }

    public function test_interval_never_passes_365_days(): void
    {
        $card = $this->set($this->me)->flashcards()->first()->id;
        $this->answer($card, true);
        $this->row($card)->forceFill(['reps' => 9, 'interval_days' => 300, 'due_at' => now()])->save();

        $this->answer($card, true)->assertOk();

        $this->assertSame(365, $this->row($card)->interval_days);
    }

    public function test_studying_again_early_does_not_push_the_card_away(): void
    {
        $card = $this->set($this->me)->flashcards()->first()->id;
        $this->answer($card, true);
        $due = $this->row($card)->due_at;

        $this->travel(2)->hours();
        for ($i = 0; $i < 5; $i++) {
            $this->answer($card, true)->assertOk();
        }

        $row = $this->row($card);
        $this->assertTrue($row->due_at->equalTo($due));
        $this->assertSame([1, 1], [$row->reps, $row->interval_days]);
        $this->assertTrue($row->last_reviewed_at->equalTo(now()));
        $this->assertSame(6, (int) $row->times_known);
    }

    public function test_a_miss_starts_over_and_is_due_now(): void
    {
        $card = $this->set($this->me)->flashcards()->first()->id;
        $this->answer($card, true);
        $this->travelTo($this->row($card)->due_at);
        $this->answer($card, true);

        $this->answer($card, false)->assertOk();

        $row = $this->row($card);
        $this->assertSame([0, 0, 2.3, 'learning'], [$row->reps, $row->interval_days, $row->ease, $row->status]);
        $this->assertTrue($row->due_at->equalTo(now()));

        // Known right after the miss: back to 1 day.
        $this->answer($card, true);
        $this->assertSame(1, $this->row($card)->interval_days);
    }

    public function test_ease_never_goes_below_1_3(): void
    {
        $card = $this->set($this->me)->flashcards()->first()->id;
        for ($i = 0; $i < 10; $i++) {
            $this->answer($card, false)->assertOk();
        }

        $this->assertSame(1.3, $this->row($card)->ease);
    }

    public function test_review_shows_only_due_cards_with_the_set_title(): void
    {
        $set = $this->set($this->me, 'just_me', 3);
        [$due, $later, ] = $set->flashcards()->get()->all();
        $this->makeDue($due);
        $this->answer($later->id, true); // tomorrow

        $this->review()
            ->assertJsonPath('data.due_count', 1)
            ->assertJsonPath('data.next_due_at', null)
            ->assertJsonPath('data.cards', [[
                'id' => $due->id, 'term' => 't0', 'definition' => 'd0', 'image_path' => null,
                'position' => 0, 'study_set_id' => $set->id, 'set_title' => 'Biology',
            ]]);
    }

    public function test_nothing_due_tells_when_the_next_card_comes(): void
    {
        $this->review()->assertJsonPath('data', ['due_count' => 0, 'next_due_at' => null, 'cards' => []]);

        $this->answer($this->set($this->me)->flashcards()->first()->id, true);

        $this->review()
            ->assertJsonPath('data.due_count', 0)
            ->assertJsonPath('data.next_due_at', '2026-12-21T10:00:00Z');
    }

    public function test_only_cards_from_sets_you_can_still_open(): void
    {
        $madePrivate = $this->set($this->other);
        $deleted     = $this->set($this->me);
        $linkShared  = $this->set($this->other, 'people_with_link');
        $public      = $this->set($this->other);
        $linkShared->rememberLinkAccess($this->me->id);
        $strangerLink = $this->set($this->other, 'people_with_link'); // never opened with its link
        foreach ([$madePrivate, $deleted, $linkShared, $public, $strangerLink] as $set) {
            $this->makeDue($set->flashcards()->first());
        }
        $this->review()->assertJsonPath('data.due_count', 4);

        $madePrivate->update(['visible_to' => 'just_me']);
        $deleted->delete();

        $response = $this->review()->assertJsonPath('data.due_count', 2);
        $this->assertEqualsCanonicalizing(
            [$linkShared->id, $public->id],
            array_column($response->json('data.cards'), 'study_set_id'),
        );
        $this->asAppUser($this->me)->getJson('/api/v1/home')->assertJsonPath('data.review.due', 2);
    }

    public function test_other_peoples_progress_is_not_mine(): void
    {
        $card = $this->set($this->me)->flashcards()->first();
        FlashcardProgress::create(['user_id' => $this->other->id, 'flashcard_id' => $card->id, 'status' => 'learning'])
            ->forceFill(['due_at' => now()->subDay()])->save();

        $this->review()->assertJsonPath('data.due_count', 0);
    }

    public function test_most_overdue_first_and_the_limit(): void
    {
        $cards = $this->set($this->me, 'everyone', 60)->flashcards()->get();
        foreach ($cards as $i => $card) {
            $this->makeDue($card, $i + 1); // the last card is the most overdue
        }

        $first = $this->review('?limit=3')->assertJsonPath('data.due_count', 60);
        $this->assertSame(
            $cards->reverse()->take(3)->pluck('id')->all(),
            array_column($first->json('data.cards'), 'id'),
        );

        foreach (['' => 20, '?limit=abc' => 20, '?limit[]=5' => 20, '?limit=0' => 1, '?limit=-9' => 1,
            '?limit=9999' => 50, '?limit=99999999999999999999' => 20] as $query => $count) {
            $this->review($query)->assertJsonCount($count, 'data.cards');
        }
    }

    public function test_answered_at_is_used_and_kept_within_the_last_7_days(): void
    {
        $cards = $this->set($this->me, 'everyone', 4)->flashcards()->pluck('id');

        // 12:00 in Somalia (+03:00) = 09:00 on the server.
        $this->answer($cards[0], true, ['answered_at' => '2026-12-19T12:00:00+03:00'])->assertOk();
        $this->assertSame('2026-12-19 09:00:00', $this->row($cards[0])->last_reviewed_at->toDateTimeString());
        $this->assertSame('2026-12-20 09:00:00', $this->row($cards[0])->due_at->toDateTimeString());

        $this->answer($cards[1], true, ['answered_at' => '2030-01-01T00:00:00Z'])->assertOk();
        $this->assertTrue($this->row($cards[1])->last_reviewed_at->equalTo(now()), 'never in the future');

        $this->answer($cards[2], true, ['answered_at' => '2020-01-01T00:00:00Z'])->assertOk();
        $this->assertTrue($this->row($cards[2])->last_reviewed_at->equalTo(now()->subDays(7)), 'at most 7 days ago');

        // Older apps don't send it.
        $this->answer($cards[3], true)->assertOk();
        $this->assertTrue($this->row($cards[3])->last_reviewed_at->equalTo(now()));
    }

    public function test_bad_answered_at_is_refused(): void
    {
        $card = $this->set($this->me)->flashcards()->first()->id;
        foreach (['not a date', ['x'], 12, str_repeat('9', 5000)] as $bad) {
            $this->answer($card, true, ['answered_at' => $bad])->assertStatus(422);
        }
        $this->assertDatabaseCount('flashcard_progress', 0);
    }

    public function test_a_late_offline_round_never_beats_a_newer_answer(): void
    {
        $card = $this->set($this->me)->flashcards()->first()->id;
        $this->answer($card, false)->assertOk(); // answered now

        // A round from yesterday arrives after it.
        $this->answer($card, true, ['answered_at' => now()->subDay()->toIso8601String()])->assertOk();

        $this->assertSame('learning', $this->row($card)->status);
    }

    public function test_the_same_offline_round_sent_twice_counts_once(): void
    {
        $card = $this->set($this->me)->flashcards()->first()->id;
        $at = ['answered_at' => now()->subHour()->toIso8601String()];

        $this->answer($card, false, $at)->assertOk();
        $this->answer($card, false, $at)->assertOk();

        $row = $this->row($card);
        $this->assertSame([1, 2.3], [(int) $row->times_missed, $row->ease]);
    }

    public function test_home_has_the_number_of_due_cards(): void
    {
        $this->asAppUser($this->me)->getJson('/api/v1/home')->assertOk()->assertJsonPath('data.review', ['due' => 0]);

        $this->makeDue($this->set($this->me)->flashcards()->first());
        $this->asAppUser($this->me)->getJson('/api/v1/home')->assertJsonPath('data.review.due', 1);

        // Sets turned off in Nova: nothing to review anywhere.
        Config::updateOrCreate(['key' => 'sets_enabled'], ['value' => '0']);
        Config::flushMemo();
        $this->asAppUser($this->me)->getJson('/api/v1/home')->assertJsonPath('data.review.due', 0);
        $this->review()->assertJsonPath('data.due_count', 0);
    }

    public function test_review_needs_a_login(): void
    {
        $this->withHeaders($this->appHeaders())->getJson('/api/v1/review')->assertUnauthorized();
    }
}
