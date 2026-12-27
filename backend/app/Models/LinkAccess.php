<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Someone opened an "anyone with the link" set or post with its share
 * code, so they may keep opening it by id (saved, recent, leaderboards).
 */
class LinkAccess extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = ['user_id', 'accessible_type', 'accessible_id'];
}
