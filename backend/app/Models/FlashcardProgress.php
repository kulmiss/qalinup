<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class FlashcardProgress extends Model
{
    protected $table = 'flashcard_progress';

    protected $fillable = ['user_id', 'flashcard_id', 'status', 'times_known', 'times_missed'];

    protected $casts = [
        'interval_days'    => 'integer',
        'ease'             => 'float',
        'reps'             => 'integer',
        'due_at'           => 'datetime',
        'last_reviewed_at' => 'datetime',
    ];
}
