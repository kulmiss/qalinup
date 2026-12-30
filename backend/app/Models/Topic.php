<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class Topic extends Model
{
    /** Sizes of the columns. */
    public const NAME_MAX = 40;
    private const SLUG_MAX = 50;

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
     * "Exam tips" → "exam-tips". Alphabets that can't be written in our
     * letters (Amharic, Chinese) keep their own: without it the topic would
     * be lost, or "Grade 9 ታሪክ" would join "Grade 9". Never longer than the
     * column.
     */
    public static function slugOf(string $name): string
    {
        $words = preg_split('/\s+/u', $name, -1, PREG_SPLIT_NO_EMPTY) ?: [];
        $ours  = collect($words)->every(fn ($word) => Str::slug($word) !== '');
        $slug  = Str::slug($name, '-', $ours ? 'en' : null);

        return mb_strlen($slug) <= self::SLUG_MAX
            ? $slug
            : rtrim(mb_substr($slug, 0, self::SLUG_MAX - 9), '-').'-'.substr(md5($slug), 0, 8);
    }

    /**
     * Slug of the English topic for a translated name ("Bayoloji" → "biology"),
     * so a picked Somali chip joins the same topic. Null if it's not one.
     */
    public static function slugForTranslatedName(string $name): ?string
    {
        $slug = self::slugOf($name);

        foreach (['so'] as $locale) {
            foreach (self::translations($locale) as $original => $translated) {
                if (self::slugOf($translated) === $slug) {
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
