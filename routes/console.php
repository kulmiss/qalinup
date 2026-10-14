<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');



Schedule::command('flashcards:prune-images')->dailyAt('03:00');

// Payments still pending after 15 min were never approved: mark them failed.
Schedule::command('payments:expire-pending')->everyFiveMinutes()->withoutOverlapping();

// Daily study reminder for people who haven't opened the app today.
// Time is set in Nova (configs: daily_reminder_time), Somalia time.
Schedule::command('reminders:daily')
    ->dailyAt(rescue(fn () => \App\Models\Config::get('daily_reminder_time', '19:00'), '19:00', false) ?: '19:00')
    ->timezone('Africa/Mogadishu')
    ->withoutOverlapping()
    ->runInBackground();

// "We miss you" email for users who haven't opened the app for a while
// (Nova configs: inactive_email_days, emails_enabled). Somalia time.
Schedule::command('emails:inactive')
    ->dailyAt('10:00')
    ->timezone('Africa/Mogadishu')
    ->withoutOverlapping()
    ->runInBackground();
