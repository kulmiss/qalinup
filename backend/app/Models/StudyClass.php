<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/** A teacher's class ("class" is a reserved word in PHP). */
class StudyClass extends Model
{
    use SoftDeletes;

    /** Letters and digits that can't be mixed up: no 0/O, 1/I/L. */
    public const CODE_CHARS = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
    public const CODE_LENGTH = 7;

    protected $table = 'classes';

    protected $fillable = ['owner_id', 'name', 'join_code'];

    protected static function booted(): void
    {
        static::creating(function (self $class) {
            if (blank($class->join_code)) {
                $class->join_code = self::newCode();
            }
        });
    }

    public static function newCode(): string
    {
        do {
            $code = '';
            for ($i = 0; $i < self::CODE_LENGTH; $i++) {
                $code .= self::CODE_CHARS[random_int(0, strlen(self::CODE_CHARS) - 1)];
            }
        } while (self::withTrashed()->where('join_code', $code)->exists());

        return $code;
    }

    /** How people type it ("abc-23 45") -> how it's stored ("ABC2345"). */
    public static function cleanCode(string $code): string
    {
        return strtoupper((string) preg_replace('/[^A-Za-z0-9]/', '', $code));
    }

    public function joinUrl(): string
    {
        return url("/c/{$this->join_code}");
    }

    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'owner_id');
    }

    public function members(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'class_members', 'class_id', 'user_id')->withPivot('joined_at');
    }

    /** Every set that was added, also ones that can't be opened now. */
    public function sets(): BelongsToMany
    {
        return $this->belongsToMany(StudySet::class, 'class_sets', 'class_id', 'study_set_id')->withPivot('created_at');
    }

    /** The sets this class really opens for its members (see StudySet). */
    public function openSets(): BelongsToMany
    {
        return $this->sets()->where(fn ($q) => $q
            ->where('study_sets.visible_to', '!=', 'just_me')
            ->orWhere('study_sets.user_id', $this->owner_id));
    }

    /** Classes $userId owns or joined. */
    public function scopeOf(Builder $query, int $userId): Builder
    {
        return $query->where(fn ($q) => $q
            ->where('classes.owner_id', $userId)
            ->orWhereHas('members', fn ($m) => $m->where('users.id', $userId)));
    }

    /** members_count and sets_count (only sets that can be opened). */
    public function scopeWithNumbers(Builder $query): Builder
    {
        return $query->withCount([
            'members',
            'sets' => fn ($q) => $q->where(fn ($w) => $w
                ->where('study_sets.visible_to', '!=', 'just_me')
                ->orWhereColumn('study_sets.user_id', 'classes.owner_id')),
        ]);
    }
}
