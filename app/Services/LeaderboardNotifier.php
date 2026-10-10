<?php

namespace App\Services;

use App\Models\DeviceToken;
use App\Models\MatchScore;
use App\Models\SpeedRoundScore;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

/**
 * "⚡ Hodan beat your Match time on Biology. Take back #2!"
 *
 * Sent to the players you just passed on a leaderboard. Only people with
 * the app on a phone (demo players are skipped), at most 10 per new
 * best, and each player hears about a set + game at most once every
 * 6 hours so it never turns into spam.
 */
class LeaderboardNotifier
{
    private const MAX_PER_EVENT = 10;
    private const QUIET_HOURS = 6;

    /** You improved your Match time from $oldMs (null = first play) to $newMs. */
    public function match(StudySet $set, int $userId, ?int $oldMs, int $newMs): void
    {
        // Passed = slower than your new time, but they were ahead of (or
        // level with) your old one.
        $passed = MatchScore::where('study_set_id', $set->id)
            ->where('user_id', '!=', $userId)
            ->where('time_ms', '>', $newMs)
            ->when($oldMs !== null, fn ($q) => $q->where('time_ms', '<=', $oldMs))
            ->whereIn('user_id', DeviceToken::select('user_id'))
            ->orderBy('time_ms')
            ->limit(self::MAX_PER_EVENT)
            ->get(['user_id', 'time_ms']);

        $time = number_format($newMs / 1000, 1) . 's';

        $this->send($set, $userId, $passed->pluck('user_id')->all(), 'match',
            fn (string $name) => "⚡ {$name} beat your Match time!",
            fn (string $title) => "They matched \"{$title}\" in {$time}. Take your spot back!",
        );
    }

    /** You improved your Speed Round score from $old (null = first) to $new. */
    public function speedRound(StudySet $set, int $userId, ?int $old, int $new, int $seconds): void
    {
        $passed = SpeedRoundScore::where('study_set_id', $set->id)
            ->where('seconds', $seconds)
            ->where('user_id', '!=', $userId)
            ->where('score', '<', $new)
            ->when($old !== null, fn ($q) => $q->where('score', '>=', $old))
            ->whereIn('user_id', DeviceToken::select('user_id'))
            ->orderByDesc('score')
            ->limit(self::MAX_PER_EVENT)
            ->get(['user_id', 'score']);

        $length = $seconds % 60 === 0 && $seconds >= 60 ? ($seconds / 60) . ' min' : "{$seconds}s";

        $this->send($set, $userId, $passed->pluck('user_id')->all(), 'speed_round',
            fn (string $name) => "⚡ {$name} beat your Speed Round score!",
            fn (string $title) => "{$new} points in a {$length} round on \"{$title}\". Take your spot back!",
        );
    }

    /**
     * @param int[] $userIds
     */
    private function send(StudySet $set, int $actorId, array $userIds, string $mode, callable $title, callable $body): void
    {
        if (!$userIds) {
            return;
        }

        $actor = User::find($actorId);
        $name  = Str::of($actor?->name ?: 'Someone')->explode(' ')->first();
        $setTitle = Str::limit($set->title, 40);
        $push = app(PushService::class);
        $sent = 0;

        foreach ($userIds as $userId) {
            // Once per set + game every few hours per person.
            $key = "overtaken:{$mode}:{$set->id}:{$userId}";
            if (!Cache::add($key, 1, now()->addHours(self::QUIET_HOURS))) {
                continue;
            }

            $push->toUser($userId, $title($name), $body($setTitle), [
                'type'   => 'leaderboard',
                'mode'   => $mode,
                'set_id' => $set->id,
            ]);
            $sent++;
        }

        Log::info('[LEADERBOARD] Overtaken pushes', [
            'set_id' => $set->id,
            'mode'   => $mode,
            'actor'  => $actorId,
            'passed' => count($userIds),
            'sent'   => $sent,
        ]);
    }
}
