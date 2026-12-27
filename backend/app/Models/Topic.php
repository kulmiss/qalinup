<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class Topic extends Model
{
    protected $fillable = ['name', 'slug', 'is_featured', 'is_active', 'created_by'];

    protected $casts = [
        'is_featured' => 'boolean',
        'is_active'   => 'boolean',
    ];

    // Only what the app needs (also hides the pivot).
    protected $visible = ['id', 'name', 'slug', 'posts_count', 'sets_count'];

    /**
     * Name in the current language: starter topics have a Somali name in
     * lang/so/topics.php (by slug). Others keep the name people typed.
     */
    protected function name(): Attribute
    {
        return Attribute::get(function ($value) {
            $slug = $this->attributes['slug'] ?? null;

            return ($slug ? self::translations()[$slug] ?? null : null) ?? (string) $value;
        });
    }

    /** slug => name in the current language (empty for English). */
    public static function translations(?string $locale = null): array
    {
        $locale ??= app()->getLocale();
        if ($locale === 'en') {
            return [];
        }

        $names = __('topics', [], $locale);

        return is_array($names) ? $names : [];
    }

    /**
     * Slug of the English topic for a translated name ("Bayoloji" → "biology"),
     * so a picked Somali chip joins the same topic. Null if it's not one.
     */
    public static function slugForTranslatedName(string $name): ?string
    {
        $slug = Str::slug($name);

        foreach (['so'] as $locale) {
            foreach (self::translations($locale) as $original => $translated) {
                if (Str::slug($translated) === $slug) {
                    return $original;
                }
            }
        }

        return null;
    }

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
