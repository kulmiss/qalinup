<?php

namespace Tests\Feature;

use App\Models\Config;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * The reminder time is typed by hand in Nova. A wrong value must never
 * stop the other scheduled jobs (payments, token pruning, emails).
 */
class ScheduleConfigTest extends TestCase
{
    use RefreshDatabase;

    public static function badTimes(): array
    {
        // typed in Nova => the cron time actually used
        return [
            ['20:15', '15 20 * * *'],
            [' 8:05 ', '5 8 * * *'],
            ['7pm', '0 19 * * *'],      // not HH:MM: the default, not 07:00
            ['19.30', '0 19 * * *'],
            ['25:00', '0 19 * * *'],    // used to crash every scheduled job
            ['18:60', '0 19 * * *'],
            ['', '0 19 * * *'],
        ];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('badTimes')]
    public function test_a_badly_typed_reminder_time_does_not_break_the_schedule(string $time, string $cron): void
    {
        Config::updateOrCreate(['key' => 'daily_reminder_time'], ['value' => $time]);
        Config::flushMemo();

        // Read the schedule again, as the server does every minute.
        $schedule = app(\Illuminate\Console\Scheduling\Schedule::class);
        $before = count($schedule->events());
        require base_path('routes/console.php');
        $events = collect(array_slice($schedule->events(), $before));
        $this->assertGreaterThan(5, $events->count(), 'every job is still scheduled');
        $reminder = $events->first(fn ($e) => str_contains((string) $e->command, 'reminders:daily'));
        $this->assertNotNull($reminder);
        $this->assertSame($cron, $reminder->expression);
        $this->assertTrue((new \Cron\CronExpression($reminder->expression))->getNextRunDate() instanceof \DateTime);
    }

    /**
     * A job the server kills halfway leaves its "I'm running" mark behind.
     * It lasted a day: no payment was closed until then, and the next day's
     * reminders (sent at the same minute) were skipped.
     */
    public function test_a_killed_job_runs_again_soon(): void
    {
        $jobs = collect(app(\Illuminate\Console\Scheduling\Schedule::class)->events())
            ->filter(fn ($e) => $e->withoutOverlapping);
        $this->assertGreaterThan(3, $jobs->count());
        foreach ($jobs as $job) {
            $this->assertLessThanOrEqual(60, $job->expiresAt, (string) ($job->command ?? $job->description));
        }
    }
}
