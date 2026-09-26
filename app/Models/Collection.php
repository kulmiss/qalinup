<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Collection extends Model
{
    protected $fillable = [
        'user_id',
        'title',
        'description',
    ];

    /**
     * A collection belongs to a user (the student who created it).
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * A collection has many questions (flashcards).
     */
    public function questions(): HasMany
    {
        return $this->hasMany(Question::class);
    }
}