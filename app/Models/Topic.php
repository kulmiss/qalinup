<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Topic extends Model
{
    protected $fillable = ['name', 'slug', 'is_featured', 'is_active', 'created_by'];

    protected $casts = [
        'is_featured' => 'boolean',
        'is_active'   => 'boolean',
    ];

    // Only what the app needs (also hides the pivot).
    protected $visible = ['id', 'name', 'slug', 'posts_count', 'sets_count'];

    public function posts()
    {
        return $this->belongsToMany(Post::class);
    }

    public function studySets()
    {
        return $this->belongsToMany(StudySet::class);
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }
}
