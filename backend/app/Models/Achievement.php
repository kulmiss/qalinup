<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Lang;

class Achievement extends Model
{
    protected $fillable = ['key', 'title', 'description', 'icon', 'metric', 'goal', 'position', 'is_active'];

    protected $casts = ['is_active' => 'boolean', 'goal' => 'integer'];

    /**
     * "{app}" in a title or description becomes the app's name.
     * In Somali (or any non-English language) the text comes from
     * lang/{locale}/achievements.php when it has this key; else the DB text.
     */
    protected function title(): Attribute
    {
        return Attribute::get(fn($v) => $this->localized('title', (string) $v));
    }

    protected function description(): Attribute
    {
        return Attribute::get(fn($v) => $this->localized('description', (string) $v));
    }

    private function localized(string $field, string $value): string
    {
        $locale = app()->getLocale();
        $key = "achievements.{$this->key}.{$field}";

        if ($locale !== 'en' && Lang::has($key, $locale, false)) {
            $value = __($key, [], $locale);
        }

        return str_replace('{app}', Config::appName(), $value);
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true)->orderBy('position');
    }
}