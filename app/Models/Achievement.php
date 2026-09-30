<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Achievement extends Model
{
    protected $fillable = ['key', 'title', 'description', 'icon', 'metric', 'goal', 'position', 'is_active'];

    protected $casts = ['is_active' => 'boolean', 'goal' => 'integer'];

    public function scopeActive($query)
    {
        return $query->where('is_active', true)->orderBy('position');
    }
}