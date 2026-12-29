<?php

namespace Tests\Feature;

use App\Models\DeviceToken;
use App\Models\GameRun;
use App\Models\Payment;
use App\Models\Plan;
use App\Models\StudySet;
use App\Models\User;
use App\Models\UserNotification;
use App\Services\PushService;
use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/**
 * Every scheduled job runs without errors, and running it twice (a
 * retry, two servers, a slow run) never sends anything twice.
 */
class SchedulerTest extends TestCase
{
    use RefreshDatabase;

    private array $pushes = [];

    protected function setUp(): void
    {
        parent::setUp();
        Mail::fake();
        $this->mock(PushService::class, function ($m) {
            $m->shouldReceive('toUser')->andReturnUsing(function (int $userId, string $title) {
                $this->pushes[] = $userId;
            });
            $m->shouldIgnoreMissing();
        });
    }

    public function test_every_scheduled_job_runs_twice_without_errors_or_duplicates(): void
    {
        // People who haven't opened the app for 21 days (reminders go
        // every 3rd day after a week away), with a phone.
        $away = collect(range(1, 5))->map(function ($i) {
            $user = User::factory()->create(['created_at' => now()->subDays(60)]);
            $user->forceFill(['last_active_at' => now()->subDays(21)])->save();
            DeviceToken::create(['user_id' => $user->id, 'token' => "token-{$i}", 'platform' => 'android']);

            return $user;
        });
        StudySet::create(['user_id' => $away[0]->id, 'title' => 'Set', 'visible_to' => 'everyone']);

        // A payment left pending, an old login token, an old game run.
        $plan = Plan::create(['name' => 'Monthly', 'price' => 2, 'days' => 30, 'is_active' => true]);
        $stuck = Payment::create(['user_id' => $away[0]->id, 'plan_id' => $plan->id, 'phone' => '615000001',
            'amount' => 2, 'status' => 'pending', 'reference_id' => 'REF-STUCK']);
        Payment::whereKey($stuck->id)->update(['created_at' => now()->subHour()]);
        $old = $away[1]->createToken('app');
        $old->accessToken->forceFill(['created_at' => now()->subDays(200)])->save();
        $run = GameRun::start($away[0]->id, StudySet::first()->id, 'match');
        GameRun::whereKey($run->id)->update(['created_at' => now()->subDays(5)]);

        // Run every job in the schedule, twice.
        $events = app(Schedule::class)->events();
        $this->assertNotEmpty($events);
        foreach ([1, 2] as $round) {
            foreach ($events as $event) {
                if ($event->command) {
                    preg_match("/artisan'? (.+)$/", $event->command, $m);
                    $this->assertSame(0, Artisan::call(trim($m[1], "'")), "{$event->command}: " . Artisan::output());
                } else {
                    $event->run(app()); // closures (game-runs:prune)
                }
            }
            if ($round === 1) {
                $pushesAfterFirst = count($this->pushes);
                $mailsAfterFirst = count(Mail::sent(\Illuminate\Mail\Mailable::class)) + count(Mail::queued(\Illuminate\Mail\Mailable::class));
            }
        }

        // Did their work...
        $this->assertSame('failed', $stuck->fresh()->status);
        $this->assertSame(0, $away[1]->tokens()->count(), 'expired login token removed');
        $this->assertSame(0, GameRun::count(), 'old game run removed');
        $this->assertGreaterThan(0, $pushesAfterFirst, 'reminders were sent');

        // ...and the second run sent nothing again.
        $this->assertSame($pushesAfterFirst, count($this->pushes), 'second run pushed again');
        $this->assertSame($mailsAfterFirst, count(Mail::sent(\Illuminate\Mail\Mailable::class)) + count(Mail::queued(\Illuminate\Mail\Mailable::class)), 'second run emailed again');
        $this->assertSame(count(array_unique($this->pushes)), count($this->pushes), 'someone got two reminders');
    }

    /** One person's error must not stop the reminders of everyone after them. */
    public function test_one_failing_reminder_does_not_stop_the_others(): void
    {
        $users = collect(range(1, 3))->map(function ($i) {
            $user = User::factory()->create(['created_at' => now()->subDays(60)]);
            $user->forceFill(['last_active_at' => now()->subDays(2)])->save();
            DeviceToken::create(['user_id' => $user->id, 'token' => "token-{$i}", 'platform' => 'android']);

            return $user;
        });
        UserNotification::creating(function ($n) use ($users) {
            if ($n->user_id === $users[0]->id) {
                throw new \RuntimeException('account deleted just now');
            }
        });

        $this->artisan('reminders:daily')->assertSuccessful();

        $this->assertSame([$users[1]->id, $users[2]->id], $this->pushes);
    }
}
