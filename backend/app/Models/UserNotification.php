<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserNotification extends Model
{
    protected $fillable = ['user_id', 'actor_id', 'type', 'title', 'body', 'data', 'post_id', 'read_at', 'achievement_id'];

    protected $casts = ['read_at' => 'datetime', 'data' => 'array'];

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
