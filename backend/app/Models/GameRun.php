<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

/**
 * A Match or Speed Round game, started on the server when the app's clock
 * starts. Scores are checked against the server's clock, so a made-up
 * time or score is refused instead of reaching the leaderboard.
 */
class GameRun extends Model
{
    /** A run must be finished within this long. */
    public const MAX_AGE_MS = 2 * 60 * 60 * 1000;

    /** Network delay allowed when sending the score. */
    public const SLACK_MS = 5000;

    /**
     * The app's clock starts before its "start" request reaches the server,
     * so the server's clock can be behind by up to this much (slow networks).
     */
    public const START_DELAY_MS = 15000;

    protected $fillable = ['token', 'user_id', 'study_set_id', 'mode', 'seconds', 'started_ms', 'result', 'used_at'];

    protected $casts = [
        'used_at' => 'datetime',
    ];

    public static function start(int $userId, int $setId, string $mode, ?int $seconds = null): self
    {
        return self::create([
            'token'        => Str::random(40),
            'user_id'      => $userId,
            'study_set_id' => $setId,
            'mode'         => $mode,
            'seconds'      => $seconds,
            'started_ms'   => self::nowMs(),
        ]);
    }

    /** The caller's run for this set and mode, if it's still fresh. */
    public static function forScore(?string $token, int $userId, int $setId, string $mode): ?self
    {
        if (!is_string($token) || $token === '') {
            return null;
        }

        $run = self::where('token', $token)
            ->where('user_id', $userId)
            ->where('study_set_id', $setId)
            ->where('mode', $mode)
            ->first();

        return $run && $run->elapsedMs() <= self::MAX_AGE_MS ? $run : null;
    }

    /**
     * Marks the run as used, with its result. Only one request can do this
     * (a re-sent score can arrive while the first is still running), so
     * only the winner saves the score and notifies.
     */
    public function claim(int $result): bool
    {
        $claimed = self::whereKey($this->id)
            ->whereNull('used_at')
            ->update(['used_at' => now(), 'result' => $result]) > 0;

        if ($claimed) {
            $this->refresh();
        }

        return $claimed;
    }

    /** Milliseconds since the run started, by the server's clock. */
    public function elapsedMs(): int
    {
        return self::nowMs() - (int) $this->started_ms;
    }

    /**
     * Match: the time sent must be how long the game really took. It can't
     * be shorter than the server's clock says (minus network delay).
     */
    public function matchTimeIsReal(int $timeMs): bool
    {
        $elapsed = $this->elapsedMs();
        $slack   = self::SLACK_MS + intdiv($timeMs, 10); // + 10% for slow phones

        return $timeMs >= $elapsed - $slack && $timeMs <= $elapsed + self::START_DELAY_MS;
    }

    /**
     * Speed Round: the round must really have run (each wrong answer takes
     * 2 seconds off the clock), there must have been time for the right
     * answers, and the points must be possible for them.
     */
    public function speedScoreIsReal(int $seconds, int $points, int $correct, int $wrong, int $bestStreak): bool
    {
        $elapsed  = $this->elapsedMs();
        $expected = max(0, $seconds - 2 * $wrong) * 1000;

        // The round took (about) as long as its clock said.
        if ($elapsed < $expected - self::START_DELAY_MS || $elapsed > $seconds * 1000 + 30_000) {
            return false;
        }

        // Every answer waits at least 250 ms (right) / 500 ms (wrong) on screen.
        if ($correct * 250 + $wrong * 500 > $elapsed + self::START_DELAY_MS) {
            return false;
        }

        if ($bestStreak > $correct || ($correct > 0 && $bestStreak < 1)) {
            return false;
        }

        return $points >= 10 * $correct && $points <= self::maxSpeedPoints($correct, $bestStreak);
    }

    /**
     * Most points for $correct right answers when no streak is longer than
     * $bestStreak. Each right answer is 10 x multiplier, and the
     * multiplier is min(1 + streak / 3, 4) (same as the app).
     */
    public static function maxSpeedPoints(int $correct, int $bestStreak): int
    {
        if ($correct < 1 || $bestStreak < 1) {
            return 0;
        }

        $streak = fn (int $n) => array_sum(array_map(
            fn ($s) => 10 * min(1 + intdiv($s, 3), 4),
            $n > 0 ? range(1, $n) : [],
        ));

        return intdiv($correct, $bestStreak) * $streak($bestStreak) + $streak($correct % $bestStreak);
    }

    private static function nowMs(): int
    {
        return (int) round(microtime(true) * 1000);
    }
}
