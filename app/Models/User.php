<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * The attributes that are mass assignable.
     * (phone, premium_until and name_changed_at are set only with forceFill.)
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
            'name_changed_at' => 'datetime',
        ];
    }

    public function collections(): HasMany
    {
        return $this->hasMany(Collection::class);
    }

    public function studySets(): HasMany
    {
        return $this->hasMany(StudySet::class);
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

    /** True while premium_until is in the future. */
    public function getIsPremiumAttribute(): bool
    {
        return $this->premium_until?->isFuture() ?? false;
    }

    /** True until the user has used their one name change. */
    public function canChangeName(): bool
    {
        return $this->name_changed_at === null;
    }

    /** Users that may appear publicly (feed, search, creators, profiles). */
    public function scopeVisibleToPublic($query)
    {
        return $query->where(fn($q) => $q->where('is_admin', false)->orWhereNull('is_admin'));
    }
}
