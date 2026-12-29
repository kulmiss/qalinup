<?php

namespace App\Models;

use App\Support\LeftoverFiles;
use Illuminate\Contracts\Translation\HasLocalePreference;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Illuminate\Support\Facades\DB;
use Laravel\Fortify\TwoFactorAuthenticatable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable implements HasLocalePreference
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasApiTokens, HasFactory, Notifiable, TwoFactorAuthenticatable;

    /**
     * The attributes that are mass assignable.
     * (phone, premium_until, daily_goal, name_changed_at, the onboarding fields,
     * last_active_at and locale are set only with forceFill.)
     *
     * @var list<string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'uid',
        'photo',
        'description',
        'status',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
        'remember_token',
        'two_factor_secret',
        'two_factor_recovery_codes',
        'premium_until', // public JSON only needs is_premium
    ];

    /**
     * Extra attributes added to every user JSON.
     *
     * @var list<string>
     */
    protected $appends = ['is_premium'];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'premium_until' => 'datetime',
            'daily_goal' => 'integer',
            'name_changed_at' => 'datetime',
            'onboarded_at' => 'datetime',
            'last_active_at' => 'datetime',
            'welcome_emailed_at' => 'datetime',
            'welcome_back_emailed_at' => 'datetime',
            'inactive_emailed_at' => 'datetime',
            'email_opt_out_at' => 'datetime',
        ];
    }

    protected static function booted(): void
    {
        // Deleted in the app or in the admin panel, for good. Foreign keys
        // remove sets, cards, posts, likes, progress, scores, achievements,
        // notifications, devices and more. This is what they don't cover.
        static::deleting(function (User $user) {
            $files = LeftoverFiles::ofUser($user);

            // Reports about this user's posts and sets.
            foreach ([Post::class, StudySet::class] as $type) {
                Report::where('reportable_type', (new $type)->getMorphClass())
                    ->whereIn('reportable_id', $type::withTrashed()->where('user_id', $user->id)->select('id'))
                    ->delete();
            }

            // Subscriptions point at payments, so they go first.
            $user->subscriptions()->delete();
            $user->payments()->delete();
            $user->tokens()->delete(); // signed out on every phone

            DB::afterCommit(fn () => $files->remove());
        });
    }

    public function collections(): HasMany
    {
        return $this->hasMany(Collection::class);
    }

    public function studySets(): HasMany
    {
        return $this->hasMany(StudySet::class);
    }

    /** Classes this user made. */
    public function ownedClasses(): HasMany
    {
        return $this->hasMany(StudyClass::class, 'owner_id');
    }

    public function posts(): HasMany
    {
        return $this->hasMany(Post::class);
    }

    public function subscriptions(): HasMany
    {
        return $this->hasMany(Subscription::class);
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class);
    }

    /** Phones this user has opened Ilays on (newest first). */
    public function devices(): HasMany
    {
        return $this->hasMany(UserDevice::class)->latest('last_seen_at');
    }

    /** Topics picked during onboarding (user_topic pivot). */
    public function interests(): BelongsToMany
    {
        return $this->belongsToMany(Topic::class, 'user_topic')->withTimestamps();
    }

    /** App language ('en' / 'so'). Laravel notifications & mail use it. */
    public function preferredLocale(): string
    {
        return \App\Support\UserLocale::of($this);
    }

    /** True while premium_until is in the future. */
    public function getIsPremiumAttribute(): bool
    {
        return $this->premium_until?->isFuture() ?? false;
    }

    /** premium_until = the end of the last subscription (null without one). */
    public function recountPremium(): void
    {
        $this->forceFill(['premium_until' => $this->subscriptions()->max('ends_at')])->save();
    }

    /** True until the user has used their one name change. */
    public function canChangeName(): bool
    {
        return $this->name_changed_at === null;
    }

    /** True once the first-time walkthrough is finished. */
    public function isOnboarded(): bool
    {
        return $this->onboarded_at !== null;
    }

    /** Users that may appear publicly (feed, search, creators, profiles). */
    public function scopeVisibleToPublic($query)
    {
        return $query->where(fn($q) => $q->where('is_admin', false)->orWhereNull('is_admin'));
    }
}
