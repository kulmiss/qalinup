<?php

namespace App\Models;

use App\Models\Concerns\HasShareCode;
use App\Support\LeftoverFiles;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\DB;

class StudySet extends Model
{
    use HasShareCode, SoftDeletes;

    protected $fillable = [
        'user_id',
        'title',
        'description',
        'visible_to',
        'editable_by',
    ];

    protected $casts = [
        'auto_hidden_at' => 'datetime',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
        'deleted_at' => 'datetime',
    ];

    /** Topics come with every set automatically. */
    protected $with = ['topics'];

    public function topics()
    {
        return $this->belongsToMany(\App\Models\Topic::class);
    }

    protected static function booted(): void
    {
        // Back in the app, so no longer "hidden by reports": if its author
        // deletes it later, closing old reports must not bring it back.
        static::restoring(function (StudySet $item) {
            $item->auto_hidden_at = null;
        });

        // Deleted for good (admin panel): its pictures must go too.
        static::forceDeleting(function (StudySet $set) {
            $files = LeftoverFiles::of(setIds: [$set->id]);
            DB::afterCommit(fn () => $files->remove());
        });
    }

    // Relationships
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function flashcards(): HasMany
    {
        return $this->hasMany(Flashcard::class)->orderBy('position');
    }

    /**
     * Sets also open for everybody in a class they were added to, private
     * ones too. But someone else's set that is "only me" stays closed: the
     * class owner can only open up their OWN private sets.
     *
     * A block doesn't close this door, or a student couldn't do the homework
     * any more. The student can leave, the teacher can remove them.
     */
    protected function orSharedWith(Builder $query, int $userId): void
    {
        $query->orWhereExists(fn ($q) => self::classDoor($q, $userId)
            ->whereColumn('class_sets.study_set_id', 'study_sets.id')
            ->where(fn ($w) => $w
                ->where('study_sets.visible_to', '!=', 'just_me')
                ->orWhereColumn('study_sets.user_id', 'classes.owner_id')));
    }

    protected function isSharedWith(int $userId): bool
    {
        return self::classDoor(DB::query(), $userId)
            ->where('class_sets.study_set_id', $this->id)
            ->when($this->visible_to === 'just_me', fn ($q) => $q->where('classes.owner_id', $this->user_id))
            ->exists();
    }

    /** Sets in the (not deleted) classes $userId owns or joined. */
    private static function classDoor($query, int $userId)
    {
        return $query->select(DB::raw(1))
            ->from('class_sets')
            ->join('classes', 'classes.id', '=', 'class_sets.class_id')
            ->whereNull('classes.deleted_at')
            ->where(fn ($q) => $q
                ->where('classes.owner_id', $userId)
                ->orWhereExists(fn ($m) => $m->select(DB::raw(1))
                    ->from('class_members')
                    ->whereColumn('class_members.class_id', 'classes.id')
                    ->where('class_members.user_id', $userId)));
    }

    /**
     * $me's studied + mastered card counts for each set.
     * Use with ->withCount(StudySet::progressCounts($me)).
     */
    public static function progressCounts(int $me): array
    {
        $progress = fn ($status = null) => fn ($q) => $q->whereExists(function ($s) use ($me, $status) {
            $s->from('flashcard_progress')
                ->whereColumn('flashcard_progress.flashcard_id', 'flashcards.id')
                ->where('flashcard_progress.user_id', $me)
                ->when($status, fn ($s) => $s->where('flashcard_progress.status', $status));
        });

        return [
            'flashcards as studied_count'  => $progress(),
            'flashcards as mastered_count' => $progress('mastered'),
        ];
    }

    /** Only content whose author isn't hidden (e.g. admins). */
    public function scopeFromVisibleAuthors($query)
    {
        return $query->whereHas('user', fn($q) => $q->visibleToPublic());
    }

    public function reports()
    {
        return $this->morphMany(\App\Models\Report::class, 'reportable');
    }
}
