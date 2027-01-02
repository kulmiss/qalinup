<?php

namespace App\Services;

use App\Models\DeviceToken;
use App\Models\MatchScore;
use App\Models\SpeedRoundScore;
use App\Models\StudySet;
use App\Models\User;
use App\Support\UserLocale;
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
        $passed = MatchScore::board($set->id, $userId)
            ->where('user_id', '!=', $userId)
            ->where('time_ms', '>', $newMs)
            ->when($oldMs !== null, fn ($q) => $q->where('time_ms', '<=', $oldMs))
            ->whereIn('user_id', DeviceToken::select('user_id'))
            ->orderBy('time_ms')
            ->limit(self::MAX_PER_EVENT)
            ->get(['user_id', 'time_ms']);

        $time = number_format($newMs / 1000, 1) . 's';

        $this->send($set, $userId, $passed->pluck('user_id')->all(), 'match',
            fn (string $name) => __('push.match_title', ['name' => $name]),
            fn (string $title) => __('push.match_body', ['title' => $title, 'time' => $time]),
        );
    }

    /** You improved your Speed Round score from $old (null = first) to $new. */
    public function speedRound(StudySet $set, int $userId, ?int $old, int $new, int $seconds): void
    {
        $passed = SpeedRoundScore::board($set->id, $userId)
            ->where('seconds', $seconds)
            ->where('user_id', '!=', $userId)
            ->where('score', '<', $new)
            ->when($old !== null, fn ($q) => $q->where('score', '>=', $old))
            ->whereIn('user_id', DeviceToken::select('user_id'))
            ->orderByDesc('score')
            ->limit(self::MAX_PER_EVENT)
            ->get(['user_id', 'score']);

        // Built per receiver, so "min" / "daqiiqo" is in their language.
        $length = fn () => $seconds % 60 === 0 && $seconds >= 60
            ? __('push.minutes', ['n' => $seconds / 60])
            : __('push.seconds', ['n' => $seconds]);

        $this->send($set, $userId, $passed->pluck('user_id')->all(), 'speed_round',
            fn (string $name) => __('push.speed_title', ['name' => $name]),
            fn (string $title) => __('push.speed_body', ['score' => $new, 'length' => $length(), 'title' => $title]),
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
        $name  = $actor?->name ? Str::of($actor->name)->explode(' ')->first() : null;
        $setTitle = Str::limit($set->title, 40);
        $push = app(PushService::class);
        $sent = 0;

        foreach ($userIds as $userId) {
            // Played it once, but it was made private since: not their business.
            if (!StudySet::openableBy($userId)->whereKey($set->id)->exists()) {
                continue;
            }

            // Once per set + game every few hours per person.
            $key = "overtaken:{$mode}:{$set->id}:{$userId}";
            if (!Cache::add($key, 1, now()->addHours(self::QUIET_HOURS))) {
                continue;
            }

            // In the receiver's app language.
            UserLocale::run($userId, fn () => $push->toUser(
                $userId,
                $title($name ?? __('push.someone')),
                $body($setTitle),
                ['type' => 'leaderboard', 'mode' => $mode, 'set_id' => $set->id],
            ));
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
