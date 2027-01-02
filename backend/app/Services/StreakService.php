<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * The study streak: days in a row you studied (your own dates, so it
 * follows your timezone). One place for home, badges and reminders, so
 * the number is the same everywhere.
 *
 * Streak freeze: every ISO week (Monday to Sunday) has 1 freeze, 2 with
 * Plus. A single missed day is bridged when its week still has one left
 * (the missed day itself doesn't add to the number). Two missed days in a
 * row always end the streak. Unused freezes don't carry over. Nothing is
 * stored: it's all worked out from the study sessions.
 */
class StreakService
{
    public const FREEZES = 1;
    public const FREEZES_PLUS = 2;

    /** Home looks back this far first; further only for a longer streak. */
    private const MAX_DAYS = 400;

    /** The streak on $today (0 = none). Today not studied yet doesn't break it. */
    public function current(int $userId, string|Carbon $today): int
    {
        return $this->summary($userId, $today)['streak'];
    }

    /**
     * The streak, and this week's freezes.
     *
     * @return array{streak: int, freezes_left: int, freeze_used_this_week: bool}
     */
    public function summary(int $userId, string|Carbon $today): array
    {
        $today   = self::dayNumber($today);
        $from    = $today - self::MAX_DAYS;
        $studied = array_flip($this->studyDays($userId, $from));
        $freezes = $this->freezesPerWeek($userId);

        // A phone ahead of the server's date may already be in tomorrow.
        $day = isset($studied[$today + 1]) ? $today + 1 : $today;
        if (! isset($studied[$day])) {
            $day--; // today isn't over yet
        }

        $streak = 0;
        $used   = []; // week => freezes used
        while (true) {
            if (isset($studied[$day])) {
                $streak++;
            } else {
                $week = self::week($day);
                if (! isset($studied[$day - 1]) || ($used[$week] ?? 0) >= $freezes($week)) {
                    break;
                }
                $used[$week] = ($used[$week] ?? 0) + 1;
            }
            $day--;

            if ($from !== null && $day <= $from) { // more than a year: load the rest
                $from    = null;
                $studied = array_flip($this->studyDays($userId));
            }
        }

        $thisWeek = self::week($today);
        $usedNow  = $used[$thisWeek] ?? 0;

        return [
            'streak'                => $streak,
            'freezes_left'          => max(0, $freezes($thisWeek) - $usedNow),
            'freeze_used_this_week' => $usedNow > 0,
        ];
    }

    /** The longest streak ever, with the same freeze rule. */
    public function best(int $userId): int
    {
        $freezes = $this->freezesPerWeek($userId);
        $best = 0;
        $run  = []; // study days of the run we're in
        $gaps = []; // its bridged days
        $prev = null;

        foreach ($this->studyDays($userId) as $day) {
            if ($prev !== null && $day - $prev === 2) {
                $gaps[] = $prev + 1;
                // Too many in that week: the run now starts after the
                // first bridged day of the week.
                $week   = self::week($prev + 1);
                $inWeek = array_values(array_filter($gaps, fn ($g) => self::week($g) === $week));
                if (count($inWeek) > $freezes($week)) {
                    $from = $inWeek[0];
                    $run  = array_filter($run, fn ($d) => $d > $from);
                    $gaps = array_filter($gaps, fn ($g) => $g > $from);
                }
            } elseif ($prev !== null && $day - $prev > 2) {
                $run = $gaps = [];
            }

            $run[] = $day;
            $best  = max($best, count($run));
            $prev  = $day;
        }

        return $best;
    }

    /**
     * Cards studied on one (local) day, for the daily goal.
     */
    public function cardsOn(int $userId, string $date): int
    {
        // A range, not "=": SQLite keeps a time in date columns.
        return (int) DB::table('study_sessions')
            ->where('user_id', $userId)
            ->where('local_date', '>=', $date)
            ->where('local_date', '<', Carbon::parse($date)->addDay()->toDateString())
            ->sum('cards_count');
    }

    /** @return int[] different study days, oldest first */
    private function studyDays(int $userId, ?int $from = null): array
    {
        return DB::table('study_sessions')
            ->where('user_id', $userId)
            ->when($from, fn ($q) => $q->where('local_date', '>=', gmdate('Y-m-d', $from * 86400)))
            ->distinct()
            ->orderBy('local_date')
            ->pluck('local_date')
            ->map(fn ($d) => self::dayNumber(substr((string) $d, 0, 10)))
            ->all();
    }

    /**
     * How many freezes a week has. Plus now: 2 every week. A week in which
     * Plus was paid keeps its 2 after Plus ends, so nobody loses a streak
     * they had just because Plus ran out.
     *
     * @return \Closure(int): int
     */
    private function freezesPerWeek(int $userId): \Closure
    {
        $plusWeeks = null;

        return function (int $week) use ($userId, &$plusWeeks): int {
            $plusWeeks ??= $this->plusWeeks($userId);
            foreach ($plusWeeks as [$from, $to]) {
                if ($week >= $from && $week <= $to) {
                    return self::FREEZES_PLUS;
                }
            }

            return self::FREEZES;
        };
    }

    /** @return array<array{int, int}> first and last week of every Plus period */
    private function plusWeeks(int $userId): array
    {
        $until = User::whereKey($userId)->value('premium_until');
        if ($until && Carbon::parse($until)->isFuture()) {
            return [[0, PHP_INT_MAX]];
        }

        return DB::table('subscriptions')->where('user_id', $userId)->get(['starts_at', 'ends_at'])
            ->map(fn ($s) => [self::week(self::dayNumber($s->starts_at)), self::week(self::dayNumber($s->ends_at))])
            ->all();
    }

    /** Days since 1970-01-01, so days can be counted with plain numbers. */
    private static function dayNumber(string|Carbon $date): int
    {
        return intdiv(strtotime(Carbon::parse($date)->toDateString() . ' UTC'), 86400);
    }

    /** Number of the ISO week (Monday to Sunday) a day is in. 1970-01-01 was a Thursday. */
    private static function week(int $day): int
    {
        return intdiv($day + 3, 7);
    }
}
