<?php

namespace App\Console\Commands;

use App\Mail\InactiveMail;
use App\Mail\PlusActivatedMail;
use App\Mail\WelcomeBackMail;
use App\Mail\WelcomeMail;
use App\Models\Payment;
use App\Models\User;
use App\Support\UserLocale;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;

/**
 * TEST ONLY: send one of the user emails to check SMTP and the design.
 * Doesn't change anything on the user (no "already sent" marks).
 *
 *   php artisan emails:test you@gmail.com welcome
 *   php artisan emails:test 12 plus --lang=so
 *   php artisan emails:test 12 inactive --to=me@gmail.com
 *
 * Types: welcome, back, plus, inactive
 */
class SendTestEmail extends Command
{
    protected $signature = 'emails:test
        {user : User id or email}
        {type=welcome : welcome, back, plus or inactive}
        {--lang= : en or so (default: the user\'s app language)}
        {--to= : Send to this address instead of the user\'s}';

    protected $description = 'Send a test email to check SMTP settings and the email design';

    public function handle(): int
    {
        $who = $this->argument('user');
        $user = is_numeric($who) ? User::find($who) : User::where('email', $who)->first();

        if (!$user) {
            $this->error("No user found for \"{$who}\".");

            return self::FAILURE;
        }

        $mail = match ($this->argument('type')) {
            'welcome'  => new WelcomeMail($user),
            'back'     => new WelcomeBackMail($user),
            'inactive' => new InactiveMail($user, 9),
            'plus'     => ($payment = Payment::where('user_id', $user->id)->where('status', 'paid')->latest('id')->first()
                ?? Payment::where('status', 'paid')->latest('id')->first())
                ? new PlusActivatedMail($user, $payment->load('plan'))
                : null,
            default    => null,
        };

        if (!$mail) {
            $this->error('Unknown type, or no paid payment to show for "plus". Types: welcome, back, plus, inactive.');

            return self::FAILURE;
        }

        $to = $this->option('to') ?: $user->email;
        $lang = UserLocale::normalize($this->option('lang')) ?? UserLocale::of($user);

        try {
            Mail::to($to)->locale($lang)->send($mail);
        } catch (\Throwable $e) {
            $this->error('Sending failed: ' . $e->getMessage());
            $this->line('Check the MAIL_* lines in .env, then run: php artisan config:clear');

            return self::FAILURE;
        }

        $this->info("Sent \"{$this->argument('type')}\" ({$lang}) to {$to}. With MAIL_MAILER=log it's in storage/logs/laravel.log.");

        return self::SUCCESS;
    }
}
