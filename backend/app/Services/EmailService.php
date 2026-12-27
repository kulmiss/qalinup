<?php

namespace App\Services;

use App\Mail\InactiveMail;
use App\Mail\PlusActivatedMail;
use App\Mail\UserMail;
use App\Mail\WelcomeBackMail;
use App\Mail\WelcomeMail;
use App\Models\Config;
use App\Models\Payment;
use App\Models\User;
use App\Support\UserLocale;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Throwable;

/**
 * The one place emails to users are sent from.
 * - In the user's app language (en / so).
 * - Never throws: a failed email must not break login or payment.
 * - Switch everything off in Nova → Configs: emails_enabled = 0.
 *
 * Sender (SMTP) settings are the MAIL_* lines in .env.
 */
class EmailService
{
    /** Opening the app after this many days away sends "welcome back". */
    public const WELCOME_BACK_AFTER_DAYS = 14;

    /** At most one "welcome back" per this many days. */
    public const WELCOME_BACK_EVERY_DAYS = 30;

    /** New account. */
    public function welcome(User $user): bool
    {
        return $this->send($user, new WelcomeMail($user), 'welcome_emailed_at');
    }

    /** Came back after a long break (called on app open). */
    public function welcomeBack(User $user): bool
    {
        $last = $user->welcome_back_emailed_at;
        if ($last && $last->gt(now()->subDays(self::WELCOME_BACK_EVERY_DAYS))) {
            return false;
        }

        return $this->send($user, new WelcomeBackMail($user), 'welcome_back_emailed_at', reminder: true);
    }

    /** Plus payment went through. */
    public function plusActivated(User $user, Payment $payment): bool
    {
        return $this->send($user, new PlusActivatedMail($user, $payment->loadMissing('plan')), null);
    }

    /** Hasn't opened the app for $days days (emails:inactive). */
    public function inactive(User $user, int $days): bool
    {
        return $this->send($user, new InactiveMail($user, $days), 'inactive_emailed_at', reminder: true);
    }

    /**
     * Reminder emails skip people who unsubscribed; account emails
     * (welcome, Plus) always go. $stamp: users column to set when sent.
     */
    private function send(User $user, UserMail $mail, ?string $stamp, bool $reminder = false): bool
    {
        $type = class_basename($mail);

        if (!Config::getBool('emails_enabled', true)) {
            return false;
        }
        if (!filter_var($user->email, FILTER_VALIDATE_EMAIL) || $user->is_admin) {
            return false;
        }
        if ($reminder && $user->email_opt_out_at) {
            return false;
        }

        try {
            Mail::to($user)->locale(UserLocale::of($user))->send($mail);

            if ($stamp) {
                // Plain query: no updated_at bump, no model events.
                DB::table('users')->where('id', $user->id)->update([$stamp => now()]);
                $user->{$stamp} = now();
            }

            Log::info('[EMAIL] Sent', ['type' => $type, 'user_id' => $user->id]);

            return true;
        } catch (Throwable $e) {
            Log::warning('[EMAIL] Send failed', [
                'type'    => $type,
                'user_id' => $user->id,
                'error'   => $e->getMessage(),
            ]);

            return false;
        }
    }
}
