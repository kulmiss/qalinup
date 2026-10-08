<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MatchScore extends Model
{
    protected $fillable = ['study_set_id', 'user_id', 'time_ms', 'plays'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}