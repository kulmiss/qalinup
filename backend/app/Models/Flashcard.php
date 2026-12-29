<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class Flashcard extends Model
{
    protected $fillable = [
        'study_set_id',
        'term',
        'definition',
        'image_path',
        'position',
    ];

    protected $casts = [
        'position' => 'integer',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    /** Sent with every card so the app can show the image. */
    protected $appends = ['image_url'];

    protected static function booted(): void
    {
        // One card deleted in the admin panel. (The app's own edits and
        // deletes don't come here: StudySetController does its pictures.)
        static::deleted(function (Flashcard $card) {
            $path = $card->image_path;
            if ($path && ! self::where('image_path', $path)->exists()) {
                DB::afterCommit(fn () => Storage::disk('public')->delete($path));
            }
        });
    }

    // Accessors
    public function getImageUrlAttribute(): ?string
    {
        if (!$this->image_path) {
            return null;
        }

        /** @var \Illuminate\Filesystem\FilesystemAdapter $disk */
        $disk = Storage::disk('public');

        return $disk->url($this->image_path);
    }

    // Relationships
    public function studySet(): BelongsTo
    {
        return $this->belongsTo(StudySet::class);
    }

    public function progress()
    {
        return $this->hasMany(\App\Models\FlashcardProgress::class);
    }
}
