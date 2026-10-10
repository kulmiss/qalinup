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
}
