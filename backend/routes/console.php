<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');



// withoutOverlapping(60): a job that was killed halfway may run again after
// that many minutes (without a number it waits a whole day).

// Website pages are made again now and then (year, settings changed by hand).
Schedule::command('pages:clear')->hourly();

Schedule::command('flashcards:prune-images')->dailyAt('03:00');

// Delete app login tokens that have expired (config/sanctum.php).
Schedule::command('sanctum:prune-expired --hours=24')->dailyAt('03:30');

// Game runs are only needed until the score is sent (GameRun::MAX_AGE_MS).
Schedule::call(fn () => \App\Models\GameRun::where('created_at', '<', now()->subDays(2))->delete())
    ->name('game-runs:prune')
    ->dailyAt('03:45')
    ->withoutOverlapping(60);

// Payments still pending after 15 min were never approved: mark them failed.
Schedule::command('payments:expire-pending')->everyFiveMinutes()->withoutOverlapping(30);

// Daily study reminder for people who haven't opened the app today.
// Time is set in Nova (configs: daily_reminder_time), Somalia time.
// Typed by hand in Nova: anything that isn't a real HH:MM time (e.g.
// "25:00", "7pm") falls back to 19:00. A bad cron time would otherwise
// stop EVERY scheduled job, not just this one.
$reminderTime = trim((string) rescue(fn () => \App\Models\Config::get('daily_reminder_time', '19:00'), '19:00', false));
if (! preg_match('/^([01]?\d|2[0-3]):[0-5]\d$/', $reminderTime)) {
    $reminderTime = '19:00';
}

Schedule::command('reminders:daily')
    ->dailyAt($reminderTime)
    ->timezone('Africa/Mogadishu')
    ->withoutOverlapping(60)
    ->runInBackground();

// "We miss you" email for users who haven't opened the app for a while
// (Nova configs: inactive_email_days, emails_enabled). Somalia time.
Schedule::command('emails:inactive')
    ->dailyAt('10:00')
    ->timezone('Africa/Mogadishu')
    ->withoutOverlapping(60)
    ->runInBackground();
