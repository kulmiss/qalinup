<?php

namespace App\Console\Commands;

use App\Models\Config;
use App\Models\DeviceToken;
use App\Models\StudySet;
use App\Models\User;
use App\Models\UserNotification;
use App\Services\PushService;
use App\Services\StreakService;
use App\Support\ReminderMessages;
use App\Support\ShareCards;
use App\Support\UserLocale;
use Illuminate\Console\Command;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

/**
 * Daily study reminder for people who haven't opened the app today:
 * a push to their phone + the same message in their in-app notifications.
 *
 *   php artisan reminders:daily               (what the scheduler runs)
 *   php artisan reminders:daily --dry-run     (show who'd get what, send nothing)
 *   php artisan reminders:daily --user=12 --force   (test on one person)
 *
 * Never spams: once a day at most, and people who've been away a long
 * time hear from us less and less (every 3 days after a week, weekly
 * after a month).
 */
class SendDailyReminders extends Command
{
    protected $signature = 'reminders:daily
        {--dry-run : Show the messages, send nothing}
        {--user= : Only this user id}
        {--force : Send even if they were active today or already reminded}';

    protected $description = 'Push a fun study reminder to people who have not used the app today';

    /** Days are Somalia days. */
    private const TZ = 'Africa/Mogadishu';

    public function handle(PushService $push): int
    {
        $force = (bool) $this->option('force');
        $dry   = (bool) $this->option('dry-run');

        if (!$force && !Config::getBool('daily_reminders_enabled', true)) {
            $this->info('Daily reminders are off (configs: daily_reminders_enabled).');

            return self::SUCCESS;
        }

        $now        = now(self::TZ);
        $todayStart = $now->copy()->startOfDay()->utc();
        $today      = $now->toDateString();
        $app        = Config::appName();

        $sent = $skipped = 0;
        $rows = [];

        // People with the app on a phone (so a push can reach them).
        User::query()
            ->whereIn('id', DeviceToken::select('user_id'))
            ->when($this->option('user'), fn ($q, $id) => $q->where('id', $id))
            ->select('id', 'name', 'locale', 'daily_goal', 'created_at', 'last_active_at')
            ->chunkById(200, function ($users) use (&$sent, &$skipped, &$rows, $push, $force, $dry, $todayStart, $today, $app, $now) {
                $ids = $users->pluck('id');

                // Last time each one used the app: launches, any API call, studying.
                $lastToken = DB::table('personal_access_tokens')
                    ->where('tokenable_type', (new User)->getMorphClass())
                    ->whereIn('tokenable_id', $ids)
                    ->groupBy('tokenable_id')
                    ->selectRaw('tokenable_id, max(last_used_at) as seen')
                    ->pluck('seen', 'tokenable_id');
                $lastStudy = DB::table('study_sessions')
                    ->whereIn('user_id', $ids)
                    ->groupBy('user_id')
                    ->selectRaw('user_id, max(created_at) as seen')
                    ->pluck('seen', 'user_id');

                foreach ($users as $user) {
                    try {
                        $lastSeen = collect([$user->last_active_at, $lastToken[$user->id] ?? null, $lastStudy[$user->id] ?? null])
                            ->filter()
                            ->map(fn ($d) => Carbon::parse($d))
                            ->max() ?? $user->created_at;

                        if (!$force) {
                            // Used the app today: nothing to remind.
                            if ($lastSeen && $lastSeen->gte($todayStart)) {
                                $skipped++;
                                continue;
                            }
                            // Away a long time: less often.
                            $away = $lastSeen ? (int) $lastSeen->copy()->tz(self::TZ)->startOfDay()->diffInDays($now->copy()->startOfDay()) : 0;
                            if (($away > 7 && $away <= 30 && $away % 3 !== 0) || ($away > 30 && $away % 7 !== 0)) {
                                $skipped++;
                                continue;
                            }
                        }

                        // In the language the user picked in the app.
                        $msg = UserLocale::run($user, fn () => ReminderMessages::pick([
                            'name'    => Str::of($user->name ?? '')->trim()->explode(' ')->first(),
                            'app'     => $app,
                            'user_id' => $user->id,
                            'day'     => $now->dayOfYear,
                            'streak'  => app(StreakService::class)->current($user->id, $today),
                            'goal_left' => $this->goalLeft($user, $today),
                            'set'     => $this->recentSet($user->id),
                            'new'     => $user->created_at?->gt(now()->subDays(7)) && !isset($lastStudy[$user->id]),
                        ]));

                        $rows[] = [$user->id, $user->name, UserLocale::of($user), $msg['title'], $msg['body']];
                        if ($dry) {
                            continue;
                        }

                        // Once a day per person, even if the command runs twice.
                        if (!$force && !Cache::add("reminder:{$user->id}:{$today}", 1, now()->addHours(36))) {
                            $skipped++;
                            continue;
                        }

                        $this->deliver($push, $user->id, $msg);
                        $sent++;
                    } catch (\Throwable $e) {
                        // Only this one: everyone after them still gets theirs.
                        $skipped++;
                        Log::error('[REMINDERS] Failed for one user', ['user_id' => $user->id, 'error' => $e->getMessage()]);
                    }
                }
            });

        if ($dry || $this->option('user')) {
            $this->table(['User', 'Name', 'Lang', 'Title', 'Message'], $rows);
        }

        $this->info($dry
            ? count($rows) . ' people would get a reminder.'
            : "Reminders sent: {$sent}, skipped: {$skipped}.");

        Log::info('[REMINDERS] Daily reminders', ['sent' => $sent, 'skipped' => $skipped, 'dry_run' => $dry]);

        return self::SUCCESS;
    }

    /** Push + in-app notification (only the newest reminder is kept). */
    private function deliver(PushService $push, int $userId, array $msg): void
    {
        $setId = $msg['set_id'] ?? null;

        // The set's preview picture makes the notification pop.
        $image = null;
        if ($setId && ($set = StudySet::with('user:id,name')->withCount('flashcards')->find($setId))) {
            $image = rescue(fn () => ShareCards::url('set', $set->share_code, ShareCards::set($set)), null, false);
        }

        UserNotification::where('user_id', $userId)->where('type', 'reminder')->delete();
        UserNotification::create([
            'user_id' => $userId,
            'type'    => 'reminder',
            'title'   => $msg['title'],
            'body'    => $msg['body'],
            'data'    => array_filter(['icon' => $msg['icon'], 'set_id' => $setId]),
        ]);

        $push->toUser($userId, $msg['title'], $msg['body'], array_filter([
            'type'   => 'reminder',
            'set_id' => $setId ? (string) $setId : null,
        ]), $image);
    }

    /** Cards still to go for today's goal (0 = no goal, or reached). */
    private function goalLeft(User $user, string $today): int
    {
        return $user->daily_goal
            ? max(0, $user->daily_goal - app(StreakService::class)->cardsOn($user->id, $today))
            : 0;
    }

    /** The set they studied most recently (last 2 weeks), with progress. */
    private function recentSet(int $userId): ?array
    {
        $setId = DB::table('study_sessions')
            ->where('user_id', $userId)
            ->whereNotNull('study_set_id')
            ->where('created_at', '>=', now()->subDays(14))
            ->latest('created_at')
            ->value('study_set_id');

        $set = $setId
            ? StudySet::openableBy($userId)
                ->withCount('flashcards')
                ->find($setId)
            : null;
        if (!$set || $set->flashcards_count < 1) {
            return null;
        }

        $mastered = DB::table('flashcard_progress')
            ->join('flashcards', 'flashcards.id', '=', 'flashcard_progress.flashcard_id')
            ->where('flashcards.study_set_id', $set->id)
            ->where('flashcard_progress.user_id', $userId)
            ->where('flashcard_progress.status', 'mastered')
            ->count();

        // Already mastered all of it: nothing to "finish".
        if ($mastered >= $set->flashcards_count) {
            return null;
        }

        return ['id' => $set->id, 'title' => $set->title, 'mastered' => $mastered, 'total' => $set->flashcards_count];
    }
}
