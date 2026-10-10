<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;

class Achievement extends Model
{
    protected $fillable = ['key', 'title', 'description', 'icon', 'metric', 'goal', 'position', 'is_active'];

    protected $casts = ['is_active' => 'boolean', 'goal' => 'integer'];

    /** "{app}" in a title or description becomes the app's name. */
    protected function title(): Attribute
    {
        return Attribute::get(fn($v) => str_replace('{app}', Config::appName(), (string) $v));
    }

    protected function description(): Attribute
    {
        return Attribute::get(fn($v) => str_replace('{app}', Config::appName(), (string) $v));
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true)->orderBy('position');
    }
}