<?php

namespace App\Console\Commands;

use App\Models\Config;
use App\Models\User;
use App\Services\EmailService;
use Illuminate\Console\Command;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * "We miss you" email for people who haven't opened the app for a while.
 *
 *   php artisan emails:inactive                 (what the scheduler runs)
 *   php artisan emails:inactive --dry-run       (who would get it, sends nothing)
 *   php artisan emails:inactive --user=12 --force   (test on one person)
 *
 * Never spams: one email per absence, then at most once a month while
 * they stay away. Unsubscribed users and admins are skipped. --limit keeps
 * each run under the hosting's hourly email limit.
 */
class SendInactiveEmails extends Command
{
    protected $signature = 'emails:inactive
        {--dry-run : Show who would get it, send nothing}
        {--user= : Only this user id}
        {--force : Send even if not inactive / already emailed}
        {--limit=100 : Most emails in one run}';

    protected $description = 'Email users who have not opened the app for a while';

    /** Same person again only after this many days. */
    private const REPEAT_DAYS = 30;

    public function handle(EmailService $emails): int
    {
        $force = (bool) $this->option('force');
        $dry   = (bool) $this->option('dry-run');
        $limit = max(1, (int) $this->option('limit'));
        $days  = max(1, Config::getInt('inactive_email_days', 7));

        if (!$force && !Config::getBool('emails_enabled', true)) {
            $this->info('Emails are off (configs: emails_enabled).');

            return self::SUCCESS;
        }

        $cutoff = now()->subDays($days);
        $sent = $skipped = 0;
        $rows = [];

        User::query()
            ->whereNotNull('email')
            ->whereNull('email_opt_out_at')
            ->where(fn ($q) => $q->where('is_admin', false)->orWhereNull('is_admin'))
            ->when($this->option('user'), fn ($q, $id) => $q->where('id', $id))
            ->when(!$force, fn ($q) => $q->where('created_at', '<=', $cutoff))
            ->chunkById(200, function ($users) use ($emails, $force, $dry, $limit, $cutoff, &$sent, &$skipped, &$rows) {
                // Last time each one used the app (app open or any API call).
                $lastToken = DB::table('personal_access_tokens')
                    ->where('tokenable_type', (new User)->getMorphClass())
                    ->whereIn('tokenable_id', $users->pluck('id'))
                    ->groupBy('tokenable_id')
                    ->selectRaw('tokenable_id, max(last_used_at) as seen')
                    ->pluck('seen', 'tokenable_id');

                foreach ($users as $user) {
                    if ($sent >= $limit) {
                        return false; // stop chunking
                    }

                    $lastSeen = collect([$user->last_active_at, $lastToken[$user->id] ?? null])
                        ->filter()
                        ->map(fn ($d) => Carbon::parse($d))
                        ->max();

                    // Never used the app (e.g. official accounts): skip.
                    if (!$lastSeen && !$force) {
                        $skipped++;
                        continue;
                    }

                    if (!$force) {
                        $seenRecently = $lastSeen->gt($cutoff);
                        $last = $user->inactive_emailed_at;
                        $emailedThisAbsence = $last && $last->gte($lastSeen);
                        $emailedRecently = $last && $last->gt(now()->subDays(self::REPEAT_DAYS));

                        if ($seenRecently || ($emailedThisAbsence && $emailedRecently)) {
                            $skipped++;
                            continue;
                        }
                    }

                    $daysAway = $lastSeen ? (int) $lastSeen->diffInDays(now()) : 0;
                    $rows[] = [$user->id, $user->name, $user->email, $daysAway];

                    if ($dry) {
                        continue;
                    }

                    $emails->inactive($user, max(1, $daysAway)) ? $sent++ : $skipped++;
                }
            });

        if ($dry || $this->option('user')) {
            $this->table(['User', 'Name', 'Email', 'Days away'], $rows);
        }

        $this->info($dry
            ? count($rows) . ' people would get the email.'
            : "Inactive emails sent: {$sent}, skipped: {$skipped}.");

        Log::info('[EMAIL] Inactive run', ['sent' => $sent, 'skipped' => $skipped, 'dry_run' => $dry]);

        return self::SUCCESS;
    }
}
