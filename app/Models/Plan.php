<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Plan extends Model
{
    protected $fillable = ['name', 'price', 'days', 'trial_days', 'is_active'];

    protected $casts = ['is_active' => 'boolean'];
}