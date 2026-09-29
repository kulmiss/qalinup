<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PostImage extends Model
{
    protected $fillable = ['post_id', 'path', 'position'];

    // Only what the app needs.
    protected $visible = ['id', 'path', 'position'];

    public function post()
    {
        return $this->belongsTo(Post::class);
    }
}