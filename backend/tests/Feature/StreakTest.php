<?php

namespace Tests\Feature;

use App\Models\Config;
use App\Models\DeviceToken;
use App\Models\Plan;
use App\Models\StudySession;
use App\Models\Subscription;
use App\Models\User;
use App\Models\UserNotification;
use App\Services\AchievementService;
use App\Services\PushService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Routing\Middleware\ThrottleRequests;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * The study streak, as people see it in 3 places: home, badges and the
 * reminder push. 2026-12-20 is a Sunday; ISO weeks run Monday to Sunday.
 */
class StreakTest extends TestCase
{
    use RefreshDatabase;

    private User $me;

    protected function setUp(): void
    {
        parent::setUp();
        $this->mock(PushService::class)->shouldIgnoreMissing();
        $this->travelTo(Carbon::parse('2026-12-20 15:00:00')); // 18:00 in Somalia
        $this->me = User::factory()->create(['name' => 'Amina Ali']);
        DeviceToken::create(['user_id' => $this->me->id, 'token' => 'phone-1', 'platform' => 'android']);
    }

    /** Studied on these days ('12-19', ...). */
    private function studied(string ...$days): void
    {
        foreach ($days as $day) {
            $session = new StudySession([
                'user_id' => $this->me->id, 'cards_count' => 5, 'duration_seconds' => 60,
                'local_date' => "2026-{$day}", 'local_hour' => 18, 'weekday' => Carbon::parse("2026-{$day}")->dayOfWeekIso,
            ]);
            $session->created_at = Carbon::parse("2026-{$day} 15:00:00")->min(now());
            $session->save();
        }
    }

    private function home(): int
    {
        return $this->asAppUser($this->me)->getJson('/api/v1/home')->assertOk()->json('data.streak');
    }

    private function best(): int
    {
        return app(AchievementService::class)->metric($this->me->id, 'study_streak');
    }

    /** The streak in the reminder push; 0 when it's about something else. */
    private function reminder(): int
    {
        $this->artisan('reminders:daily', ['--user' => $this->me->id, '--force' => true])->assertSuccessful();
        $title = UserNotification::where('user_id', $this->me->id)->where('type', 'reminder')->sole()->title;

        for ($n = 2; $n < 60; $n++) {
            foreach (array_keys(__('reminders.streak')) as $i) {
                $icon = __("reminders.streak.{$i}.icon");
                $text = __("reminders.streak.{$i}.title", ['name' => 'Amina', 'streak' => $n, 'next' => $n + 1, 'app' => 'x']);
                if ($title === "{$icon} {$text}" && str_contains($text, (string) $n)) {
                    return $n;
                }
            }
        }

        return 0;
    }

    // ---- How it always worked (written before freezes existed) ----

    public function test_nothing_studied_is_no_streak(): void
    {
        $this->assertSame([0, 0, 0], [$this->home(), $this->best(), $this->reminder()]);
    }

    public function test_days_in_a_row_count_the_same_in_all_3_places(): void
    {
        $this->studied('12-15', '12-16', '12-17', '12-18', '12-19');

        $this->assertSame([5, 5, 5], [$this->home(), $this->best(), $this->reminder()]);
    }

    public function test_today_counts_too_and_two_rounds_a_day_count_once(): void
    {
        $this->studied('12-18', '12-19', '12-19', '12-20', '12-20');

        $this->assertSame([3, 3], [$this->home(), $this->best()]);
    }

    public function test_two_missed_days_end_the_streak_but_the_best_stays(): void
    {
        $this->studied('12-10', '12-11', '12-12', '12-13', '12-17');

        $this->assertSame([0, 4, 0], [$this->home(), $this->best(), $this->reminder()]);
    }

    public function test_a_day_ahead_of_the_server_counts(): void
    {
        // 21:30 UTC = already tomorrow in Somalia.
        $this->travelTo(Carbon::parse('2026-12-20 21:30:00'));
        $this->studied('12-19', '12-20', '12-21');

        $this->assertSame([3, 3], [$this->home(), $this->best()]);
    }

    public function test_only_my_own_days_count(): void
    {
        $this->studied('12-18', '12-19');
        $me = $this->me;
        $this->me = User::factory()->create();
        $this->studied('12-16', '12-17');
        $this->me = $me;

        $this->assertSame([2, 2], [$this->home(), $this->best()]);
    }

    // ---- Streak freeze ----

    /** Home (with the phone's date), best and the reminder. */
    private function all3(): array
    {
        return [$this->home(), $this->best(), $this->reminder()];
    }

    private function today(string $query = ''): array
    {
        return $this->asAppUser($this->me)->getJson("/api/v1/home{$query}")->assertOk()->json('data.today');
    }

    private function makePlus(): void
    {
        $this->me->forceFill(['premium_until' => now()->addMonth()])->save();
    }

    public function test_one_missed_day_is_bridged_and_not_counted(): void
    {
        $this->studied('12-14', '12-15', '12-17', '12-18', '12-19'); // missed Wednesday

        $this->assertSame([5, 5, 5], $this->all3());
        $today = $this->today();
        $this->assertSame([0, true], [$today['freezes_left'], $today['freeze_used_this_week']]);
    }

    public function test_yesterday_missed_is_bridged_while_today_is_still_open(): void
    {
        $this->studied('12-16', '12-17', '12-18'); // missed Saturday, today is Sunday

        $this->assertSame([3, 3, 3], $this->all3());
        $this->assertSame(0, $this->today()['freezes_left']);
    }

    public function test_a_second_missed_day_in_the_same_week_breaks_it(): void
    {
        $this->studied('12-14', '12-16', '12-18', '12-19'); // missed Tuesday and Thursday

        // Counted back: Thursday is bridged, Tuesday isn't.
        $this->assertSame([3, 3, 3], $this->all3());
    }

    public function test_plus_has_two_freezes_a_week(): void
    {
        $this->studied('12-14', '12-16', '12-18', '12-19');
        $this->makePlus();

        $this->assertSame([4, 4, 4], $this->all3());
        $this->assertSame(0, $this->today()['freezes_left']);
    }

    public function test_two_missed_days_in_a_row_break_it_even_with_plus(): void
    {
        $this->studied('12-14', '12-15', '12-18', '12-19');
        $this->makePlus();
        $this->assertSame([2, 2, 2], $this->all3());

        // Also when the two days are in different weeks (Sunday + Monday).
        StudySession::query()->delete();
        $this->studied('12-11', '12-12', '12-15', '12-16', '12-17', '12-18', '12-19');
        $this->assertSame([5, 5, 5], $this->all3());
    }

    public function test_every_week_has_its_own_freeze_and_they_dont_carry_over(): void
    {
        // One missed day in each of 3 weeks: Dec 3, Dec 9, Dec 16.
        $this->studied('12-01', '12-02', '12-04', '12-05', '12-06', '12-07', '12-08', '12-10', '12-11',
            '12-12', '12-13', '12-14', '12-15', '12-17', '12-18', '12-19');
        $this->assertSame([16, 16, 16], $this->all3());

        // Sunday Dec 13 and Tuesday Dec 15: two weeks, one freeze each.
        StudySession::query()->delete();
        $this->studied('12-12', '12-14', '12-16', '12-17', '12-18', '12-19');
        $this->assertSame([6, 6, 6], $this->all3());
    }

    public function test_the_best_streak_finds_the_longest_part(): void
    {
        // Week of Dec 7: missed the 8th and the 10th (one too many), then on.
        $this->studied('12-01', '12-02', '12-03', '12-04', '12-05', '12-06', '12-07', '12-09', '12-11', '12-12');

        // Dec 1-9 with the 8th bridged = 8 days; Dec 9-12 = 3.
        $this->assertSame(8, $this->best());
        $this->assertSame(0, $this->home());
    }

    public function test_the_streak_survives_when_plus_ends(): void
    {
        $plan = Plan::create(['name' => 'Monthly', 'price' => 2, 'days' => 30, 'is_active' => true]);
        Subscription::create(['user_id' => $this->me->id, 'plan_id' => $plan->id, 'is_trial' => false,
            'starts_at' => '2026-11-20 10:00:00', 'ends_at' => '2026-12-11 10:00:00']);
        $this->assertFalse($this->me->refresh()->is_premium);
        // Two misses in the last Plus week (Dec 8 and 10), none after.
        $this->studied('12-07', '12-09', '12-11', '12-12', '12-13', '12-14', '12-15', '12-16', '12-17', '12-18', '12-19');

        $this->assertSame([11, 11, 11], $this->all3());
        $this->assertSame(1, $this->today()['freezes_left']); // this week: no Plus
    }

    public function test_a_streak_of_more_than_a_year_keeps_counting(): void
    {
        $row = ['user_id' => $this->me->id, 'cards_count' => 5, 'duration_seconds' => 60, 'local_hour' => 18, 'weekday' => 1];
        for ($i = 0; $i < 450; $i++) {
            $rows[] = $row + ['local_date' => now()->subDays($i)->toDateString(), 'created_at' => now()->subDays($i)];
        }
        DB::table('study_sessions')->insert($rows);

        $this->assertSame(450, $this->best());
        $this->assertSame(450, $this->home());
    }

    public function test_the_end_of_a_year(): void
    {
        $this->travelTo(Carbon::parse('2027-01-02 15:00:00'));
        $this->studied('12-28', '12-29', '12-31'); // ISO week 53; missed the 30th

        // Jan 1 (missed too, same week) takes the freeze, so the 30th breaks it.
        $this->assertSame([1, 3], [$this->home(), $this->best()]);

        $this->makePlus();
        $this->assertSame(3, $this->home());
    }

    // ---- Daily goal ----

    public function test_today_counts_only_todays_cards(): void
    {
        $this->studied('12-19', '12-20', '12-20'); // 5 cards each

        $this->assertSame([
            'date' => '2026-12-20', 'goal' => null, 'done' => 10, 'freezes_left' => 1, 'freeze_used_this_week' => false,
        ], $this->today());
    }

    public function test_the_phones_date_is_used_when_it_is_close(): void
    {
        $this->studied('12-19', '12-20', '12-20');

        $this->assertSame(5, $this->today('?today=2026-12-19')['done']);
        $this->assertSame(['2026-12-21', 0], array_slice(array_values(array_diff_key($this->today('?today=2026-12-21'), ['goal' => 1])), 0, 2));

        // Too far off, or nonsense: the server's date.
        foreach (['2026-12-17', '2026-12-23', '2026-02-31', 'today', '', '20-12-2026', '2026-12-19 10:00'] as $bad) {
            $this->assertSame('2026-12-20', $this->today('?today=' . urlencode($bad))['date'], $bad);
        }
        $this->assertSame('2026-12-20', $this->today('?today[]=2026-12-19')['date']);
    }

    public function test_setting_and_removing_the_goal(): void
    {
        $this->withoutMiddleware(ThrottleRequests::class);
        $goal = fn ($cards) => $this->asAppUser($this->me)->postJson('/api/v1/user/daily-goal', ['cards' => $cards]);
        $me   = fn () => $this->asAppUser($this->me->refresh())->getJson('/api/v1/user/me')->json('data');
        $this->assertArrayHasKey('daily_goal', $me());
        $this->assertNull($me()['daily_goal']);

        foreach ([10, 20, 30, 50] as $cards) {
            $goal($cards)->assertOk()->assertJsonPath('data.daily_goal', $cards);
            $this->assertSame($cards, $me()['daily_goal']);
            $this->assertSame($cards, $this->today()['goal']);
        }

        foreach ([0, 5, 15, -10, 1000, 10.5, 'many', '', [10], true] as $bad) {
            $response = $goal($bad);
            // Laravel turns "" into null before we see it: that's "no goal".
            $bad === '' ? $response->assertOk() : $response->assertStatus(422);
            $goal(50);
        }
        $this->asAppUser($this->me)->postJson('/api/v1/user/daily-goal', [])->assertStatus(422);
        $this->assertSame(50, $me()['daily_goal']);

        $goal(null)->assertOk()->assertJsonPath('data.daily_goal', null);
        $this->assertNull($me()['daily_goal']);
    }

    public function test_the_reminder_mentions_the_goal_only_when_it_isnt_reached(): void
    {
        $body = function () {
            $this->reminder();

            return UserNotification::where('user_id', $this->me->id)->sole()->body;
        };
        $this->assertStringNotContainsString('goal today', $body());

        $this->me->forceFill(['daily_goal' => 10])->save();
        $this->studied('12-20');
        $this->assertStringContainsString('🎯 5 cards to reach your goal today.', $body());

        $this->studied('12-20');
        $this->assertStringNotContainsString('goal today', $body());

        $this->me->forceFill(['daily_goal' => 20, 'locale' => 'so'])->save();
        $this->assertStringContainsString('10 kaar', $body());
    }

    public function test_streak_and_today_work_with_sets_turned_off(): void
    {
        Config::updateOrCreate(['key' => 'sets_enabled'], ['value' => '0']);
        Config::flushMemo();
        $this->assertSame('2026-12-20', $this->today()['date']);
    }
}
