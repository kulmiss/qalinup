<?php

namespace App\Models;

use App\Services\AchievementService;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

class Subscription extends Model
{
    protected $fillable = ['user_id', 'plan_id', 'payment_id', 'is_trial', 'starts_at', 'ends_at'];

    protected $casts = [
        'is_trial' => 'boolean',
        'starts_at' => 'datetime',
        'ends_at' => 'datetime',
    ];

    protected static function booted(): void
    {
        // Empty dates: start when current premium ends (or now), length from the plan.
        static::creating(function (Subscription $sub) {
            if (! $sub->starts_at) {
                $user = $sub->user;
                $sub->starts_at = $user?->is_premium ? $user->premium_until : now();
            }

            if (! $sub->ends_at) {
                $days = $sub->is_trial ? $sub->plan->trial_days : $sub->plan->days;
                $sub->ends_at = $sub->starts_at->copy()->addDays($days);
            }
        });

        // Keep the user's premium_until in sync on create, edit and delete.
        static::saved(fn (Subscription $sub) => $sub->syncUser());
        static::deleted(fn (Subscription $sub) => $sub->syncUser());

        // Moved to another user in the admin panel: the first one loses it.
        static::updated(function (Subscription $sub) {
            if ($sub->wasChanged('user_id')) {
                User::find($sub->getOriginal('user_id'))?->recountPremium();
            }
        });

        // Paid Plus unlocks the "Became Pro" achievement (after the
        // payment's transaction is saved, so the push never comes early).
        static::created(function (Subscription $sub) {
            if ($sub->is_trial) {
                return;
            }
            $userId = (int) $sub->user_id;
            DB::afterCommit(
                fn () => app(AchievementService::class)->check($userId, ['plus_subscriptions'])
            );
        });
    }

    public function syncUser(): void
    {
        User::find($this->user_id)?->recountPremium();
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function plan()
    {
        return $this->belongsTo(Plan::class);
    }

    public function payment()
    {
        return $this->belongsTo(Payment::class);
    }
}