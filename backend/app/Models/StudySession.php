<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class StudySession extends Model
{
    public const UPDATED_AT = null; // only created_at

    protected $fillable = [
        'user_id', 'study_set_id', 'set_owner_id', 'mode', 'cards_count',
        'duration_seconds', 'local_date', 'local_hour', 'weekday', 'client_id',
    ];

    protected $casts = ['local_date' => 'date'];
}