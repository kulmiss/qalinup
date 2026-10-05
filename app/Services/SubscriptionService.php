<?php

namespace App\Services;

use App\Models\Plan;
use App\Models\Subscription;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class SubscriptionService
{
    /** Add days of premium, on top of any time the user still has. */
    public function activate(User $user, Plan $plan, int $days, bool $isTrial = false, ?int $paymentId = null): Subscription
    {
        return DB::transaction(function () use ($user, $plan, $days, $isTrial, $paymentId) {
            $user = User::lockForUpdate()->find($user->id);

            $start = $user->is_premium ? $user->premium_until : now();
            $end = $start->copy()->addDays($days);

            // The Subscription model updates the user's premium_until itself.
            return Subscription::create([
                'user_id' => $user->id,
                'plan_id' => $plan->id,
                'payment_id' => $paymentId,
                'is_trial' => $isTrial,
                'starts_at' => $start,
                'ends_at' => $end,
            ]);
        });
    }

    public function canUseTrial(User $user): bool
    {
        return ! $user->is_premium
            && ! $user->subscriptions()->where('is_trial', true)->exists();
    }

    public function status(User $user): array
    {
        $user->refresh();

        return [
            'is_premium' => $user->is_premium,
            'premium_until' => $user->premium_until?->toIso8601String(),
            'trial_available' => $this->canUseTrial($user),
        ];
    }
}
