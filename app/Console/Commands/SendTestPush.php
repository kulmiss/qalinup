<?php

namespace App\Console\Commands;

use App\Models\DeviceToken;
use App\Models\User;
use App\Services\PushService;
use Illuminate\Console\Command;

/**
 * TEST ONLY: send a push to one user's phone(s).
 *
 *   php artisan push:test you@example.com
 *   php artisan push:test 12 --title="Hello" --body="It works!"
 */
class SendTestPush extends Command
{
    protected $signature = 'push:test
        {user : User id or email}
        {--title=🔔 Test notification : Notification title}
        {--body=If you can see this, push notifications work! : Notification body}';

    protected $description = 'Send a test push notification to a user';

    public function handle(PushService $push): int
    {
        $who = $this->argument('user');
        $user = is_numeric($who)
            ? User::find($who)
            : User::where('email', $who)->first();

        if (!$user) {
            $this->error("No user found for \"{$who}\".");
            return self::FAILURE;
        }

        $phones = DeviceToken::where('user_id', $user->id)->count();
        if (!$phones) {
            $this->error("{$user->name} has no phone registered. Open the app once while logged in, then try again.");
            return self::FAILURE;
        }

        $push->toUser($user->id, $this->option('title'), $this->option('body'), ['type' => 'test']);

        $this->info("Sent to {$user->name} ({$phones} phone(s)). Check storage/logs/laravel.log if it doesn't arrive.");
        return self::SUCCESS;
    }
}
