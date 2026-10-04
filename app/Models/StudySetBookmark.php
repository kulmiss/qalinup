<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A whole study set saved to a user's library. */
class StudySetBookmark extends Model
{
    protected $fillable = ['user_id', 'study_set_id'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function studySet(): BelongsTo
    {
        return $this->belongsTo(StudySet::class);
    }
}