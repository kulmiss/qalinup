<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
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
