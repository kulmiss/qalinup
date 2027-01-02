<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SpeedRoundScore extends Model
{
    protected $fillable = [
        'study_set_id',
        'user_id',
        'seconds',
        'score',
        'correct',
        'best_streak',
        'plays',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    /** This set's scores as $userId sees them: without blocked people. */
    public function scopeBoard($query, int $setId, int $userId)
    {
        return UserBlock::hide($query->where('study_set_id', $setId), 'user_id', $userId);
    }
}
