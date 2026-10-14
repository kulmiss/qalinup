<?php

namespace App\Services;

use App\Support\UserLocale;
use App\Models\Achievement;
use App\Models\Flashcard;
use App\Models\Post;
use App\Models\PostImage;
use App\Models\PostLike;
use App\Models\StudySession;
use App\Models\StudySet;
use App\Models\Subscription;
use App\Models\User;
use App\Models\UserAchievement;
use App\Models\UserNotification;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class AchievementService
{
    /** Metrics that change when a study session is logged. */
    public const STUDY_METRICS = [
        'study_sessions',
        'cards_studied',
        'study_streak',
        'study_days',
        'sets_studied',
        'others_sets_studied',
        'night_sessions',
        'early_sessions',
        'friday_sessions',
    ];

    /** Every metric the app can count. */
    public const METRICS = [
        'sets_created',
        'cards_created',
        'posts_created',
        'photos_posted',
        'likes_received',
        'likes_given',
        'topics_used',
        'study_sessions',
        'cards_studied',
        'study_streak',
        'study_days',
        'sets_studied',
        'others_sets_studied',
        'my_sets_studied_by_others',
        'night_sessions',
        'early_sessions',
        'friday_sessions',
        'account_age_days',
        'largest_set',
        'plus_subscriptions',
    ];

    /** Current count for one metric. */
    public function metric(int $userId, string $metric): int
    {
        $myPosts    = Post::where('user_id', $userId)->select('id');
        $mySets     = StudySet::where('user_id', $userId)->select('id');
        $mySessions = fn() => StudySession::where('user_id', $userId);

        return match ($metric) {
            // ---- Creating ----
            'sets_created'   => StudySet::where('user_id', $userId)->count(),
            'cards_created'  => Flashcard::whereIn('study_set_id', $mySets)->count(),
            'posts_created'  => Post::where('user_id', $userId)->count(),
            'photos_posted'  => PostImage::whereIn('post_id', $myPosts)->count(),
            'largest_set'    => (int) (Flashcard::whereIn('study_set_id', $mySets)
                ->selectRaw('study_set_id, COUNT(*) as c')
                ->groupBy('study_set_id')
                ->orderByDesc('c')
                ->value('c') ?? 0),

            // ---- Community ----
            'likes_received' => PostLike::whereIn('post_id', $myPosts)
                ->where('user_id', '!=', $userId)
                ->count(),
            'likes_given'    => PostLike::where('user_id', $userId)
                ->whereIn('post_id', Post::where('user_id', '!=', $userId)->select('id'))
                ->count(),
            'topics_used'    => DB::table('post_topic')->whereIn('post_id', $myPosts)->pluck('topic_id')
                ->merge(DB::table('study_set_topic')->whereIn('study_set_id', $mySets)->pluck('topic_id'))
                ->unique()
                ->count(),

            // ---- Studying ----
            'study_sessions'      => $mySessions()->count(),
            'cards_studied'       => (int) $mySessions()->sum('cards_count'),
            'study_days'          => $mySessions()->distinct()->count('local_date'),
            'study_streak'        => $this->bestStreak($userId),
            'sets_studied'        => $mySessions()->whereNotNull('study_set_id')
                ->distinct()->count('study_set_id'),
            'others_sets_studied' => $mySessions()->whereNotNull('study_set_id')
                ->where('set_owner_id', '!=', $userId)
                ->distinct()->count('study_set_id'),
            'my_sets_studied_by_others' => StudySession::where('set_owner_id', $userId)
                ->where('user_id', '!=', $userId)
                ->distinct()->count('user_id'),
            'night_sessions'      => $mySessions()
                ->where(fn($q) => $q->where('local_hour', '>=', 23)->orWhere('local_hour', '<', 4))
                ->count(),
            'early_sessions'      => $mySessions()->whereBetween('local_hour', [5, 6])->count(),
            'friday_sessions'     => $mySessions()->where('weekday', 5)
                ->distinct()->count('local_date'),

            // ---- Membership ----
            'account_age_days' => (int) optional(User::find($userId)?->created_at)
                ?->diffInDays(now()),
            // Paid Plus subscriptions (free trials don't count).
            'plus_subscriptions' => Subscription::where('user_id', $userId)
                ->where('is_trial', false)
                ->count(),

            default => 0,
        };
    }

    /** Longest run of consecutive study days. */
    private function bestStreak(int $userId): int
    {
        $days = StudySession::where('user_id', $userId)
            ->distinct()
            ->orderBy('local_date')
            ->pluck('local_date')
            ->map(fn($d) => Carbon::parse($d)->startOfDay());

        $best = 0;
        $run  = 0;
        $prev = null;

        foreach ($days as $day) {
            $run  = ($prev && $prev->copy()->addDay()->equalTo($day)) ? $run + 1 : 1;
            $best = max($best, $run);
            $prev = $day;
        }

        return $best;
    }

    /**
     * Unlock anything newly reached for these metrics.
     * $silent = true: no notification/push (used for catching up).
     * Returns the newly unlocked achievements.
     */
    public function check(int $userId, array $metrics, bool $silent = false): array
    {
        try {
            $already = UserAchievement::where('user_id', $userId)->pluck('achievement_id');

            $candidates = Achievement::active()
                ->whereIn('metric', $metrics)
                ->whereNotIn('id', $already)
                ->get();

            if ($candidates->isEmpty()) {
                return [];
            }

            $unlocked = [];

            foreach ($candidates->groupBy('metric') as $metric => $group) {
                $count = $this->metric($userId, (string) $metric);

                /** @var Achievement $achievement */
                foreach ($group as $achievement) {
                    if ($count < $achievement->goal) {
                        continue;
                    }

                    $row = UserAchievement::firstOrCreate(
                        ['user_id' => $userId, 'achievement_id' => $achievement->id],
                        ['unlocked_at' => now()],
                    );
                    if (!$row->wasRecentlyCreated) {
                        continue; // a parallel request got there first
                    }

                    $unlocked[] = $achievement;
                }
            }

            // Several at once (e.g. first set + first cards): one push, not five.
            if ($unlocked && !$silent) {
                $this->announce($userId, $unlocked);
            }

            if ($unlocked) {
                Log::info('[ACHIEVEMENT] Unlocked', [
                    'user_id' => $userId,
                    'keys'    => array_map(fn(Achievement $a) => $a->key, $unlocked),
                    'silent'  => $silent,
                ]);
            }

            return $unlocked;
        } catch (\Throwable $e) {
            // Never break the action that triggered the check.
            Log::warning('[ACHIEVEMENT] Check failed', [
                'user_id' => $userId,
                'metrics' => $metrics,
                'error'   => $e->getMessage(),
            ]);
            return [];
        }
    }

    /**
     * One in-app notification per badge, but a single push for the batch.
     *
     * @param Achievement[] $achievements
     */
    private function announce(int $userId, array $achievements): void
    {
        foreach ($achievements as $a) {
            UserNotification::create([
                'user_id'        => $userId,
                'actor_id'       => null,
                'type'           => 'achievement',
                'achievement_id' => $a->id,
            ]);
        }

        $first = $achievements[0];
        $more  = count($achievements) - 1;

        // Badge name and texts in the user's app language.
        UserLocale::run($userId, fn () => app(PushService::class)->toUser(
            $userId,
            $more > 0
                ? __('push.achievement_many', ['title' => $first->title, 'count' => $more])
                : __('push.achievement_one', ['title' => $first->title]),
            "{$first->icon} {$first->description}",
            ['type' => 'achievement', 'key' => $first->key],
        ));
    }

    /** Everything, with progress, for the Profile page. */
    public function listFor(int $userId): array
    {
        // achievement_id => unlocked_at (raw value; parsed below)
        $unlocked = UserAchievement::where('user_id', $userId)
            ->pluck('unlocked_at', 'achievement_id');

        $all    = Achievement::active()->get();
        $counts = [];

        foreach ($all->pluck('metric')->unique() as $metric) {
            $counts[$metric] = $this->metric($userId, (string) $metric);
        }

        return $all->map(function (Achievement $a) use ($unlocked, $counts) {
            $at = $unlocked->get($a->id);

            return [
                'key'         => $a->key,
                'title'       => $a->title,
                'description' => $a->description,
                'icon'        => $a->icon,
                'metric'      => $a->metric,
                'goal'        => $a->goal,
                'progress'    => $counts[$a->metric] ?? 0,
                // Works whether pluck gave a Carbon or a plain string.
                'unlocked_at' => $at ? Carbon::parse($at)->toISOString() : null,
            ];
        })->values()->all();
    }
}
