<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserNotification extends Model
{
    protected $fillable = ['user_id', 'actor_id', 'type', 'title', 'body', 'data', 'post_id', 'read_at', 'achievement_id'];

    protected $casts = ['read_at' => 'datetime', 'data' => 'array'];

    /** $userId's notifications, without likes from blocked people. */
    public function scopeShownTo($query, int $userId)
    {
        return $query->where('user_id', $userId)
            ->where(fn ($q) => $q
                ->whereNull('actor_id')
                ->orWhere(fn ($w) => UserBlock::hide($w, 'actor_id', $userId)));
    }

    public function actor()
    {
        return $this->belongsTo(User::class, 'actor_id');
    }

    public function post()
    {
        // Show the excerpt even if the post was later hidden.
        return $this->belongsTo(Post::class)->withTrashed();
    }

    public function achievement()
    {
        return $this->belongsTo(Achievement::class);
    }
}
