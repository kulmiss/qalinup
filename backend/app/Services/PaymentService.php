<?php

namespace App\Services;

use App\Models\Config;
use App\Models\Payment;
use App\Models\User;
use App\Models\UserNotification;
use App\Support\UserLocale;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * The one place a payment changes status. Used by the app's subscribe
 * request AND the Waafi webhook, so whichever arrives first wins and the
 * other does nothing (no double premium).
 */
class PaymentService
{
    public function __construct(
        private SubscriptionService $subscriptions,
        private PushService $push,
        private EmailService $emails,
    ) {}

    /**
     * Mark paid and give premium. Works from "pending" or "failed"
     * (a webhook can confirm money we thought had failed).
     * Returns true only the first time, so the caller notifies once.
     */
    public function markPaid(Payment $payment, ?string $transactionId, string $note): bool
    {
        $activated = DB::transaction(function () use ($payment, $transactionId, $note) {
            $payment = Payment::lockForUpdate()->find($payment->id);

            // Gone: the account was deleted while the payment was being confirmed.
            if (! $payment || $payment->status === 'paid') {
                return false;
            }

            $payment->update([
                'status' => 'paid',
                'transaction_id' => $transactionId ?: $payment->transaction_id,
                'note' => $note,
            ]);

            // The number that just paid becomes the account's number (locked
            // from now on). Skipped if another account already owns it, so a
            // clash can never stop premium from being given for real money.
            $user = $payment->user;
            if (! $user->phone && $payment->phone) {
                try {
                    // Own savepoint: another payment from this number can link
                    // it at the same moment, and that must not undo this one.
                    $linked = DB::transaction(fn () => User::where('phone', $payment->phone)->whereKeyNot($user->id)->doesntExist()
                        && $user->forceFill(['phone' => $payment->phone])->save());
                } catch (UniqueConstraintViolationException) {
                    $user->refresh();
                    $linked = false;
                }

                if (! $linked) {
                    Log::critical('[PAYMENT] Paid from a number another account owns, not linked', [
                        'payment_id' => $payment->id,
                        'user_id' => $user->id,
                    ]);
                }
            }

            $this->subscriptions->activate($user, $payment->plan, $payment->plan->days, paymentId: $payment->id);

            return true;
        }, 3);

        if ($activated) {
            $this->notifyActivated($payment->fresh(['user', 'plan']));
        }

        return $activated;
    }

    /** Mark failed, but only if still pending (never undo a paid one). */
    public function markFailed(Payment $payment, string $note): bool
    {
        return Payment::whereKey($payment->id)
            ->where('status', 'pending')
            ->update(['status' => 'failed', 'note' => $note]) > 0;
    }

    /** In-app notification + push. Never throws: premium is already active. */
    private function notifyActivated(Payment $payment): void
    {
        $user = $payment->user;

        try {
            UserNotification::create([
                'user_id' => $user->id,
                'type' => 'premium_activated',
            ]);
        } catch (Throwable $e) {
            Log::warning('[PAYMENT] Notification create failed', [
                'user_id' => $user->id,
                'error' => $e->getMessage(),
            ]);
        }

        try {
            // In the user's app language.
            UserLocale::run($user, function () use ($user, $payment) {
                $until = $user->premium_until?->format(__('push.date_format'));
                $plan = $payment->plan->name;

                $this->push->toUser(
                    $user->id,
                    __('push.premium_title', ['app' => Config::appName()]),
                    $until
                        ? __('push.premium_body_until', ['plan' => $plan, 'date' => $until])
                        : __('push.premium_body', ['plan' => $plan]),
                    [
                        'type' => 'premium_activated',
                        'premium_until' => $user->premium_until?->toIso8601String() ?? '',
                    ],
                );
            });
        } catch (Throwable $e) {
            Log::warning('[PAYMENT] Push failed', [
                'user_id' => $user->id,
                'error' => $e->getMessage(),
            ]);
        }

        // Email with the plan, end date and receipt. Never throws.
        $this->emails->plusActivated($user->fresh(), $payment);
    }
}
