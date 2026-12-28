<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

/**
 * "blocker" blocked "blocked". It works both ways: neither sees the other's
 * profile, posts, sets, likes or scores. Classes keep working (see StudySet).
 */
class UserBlock extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = ['blocker_id', 'blocked_id'];

    /**
     * Leaves out rows whose $column is someone $userId blocked, or who
     * blocked $userId. $column must not be null.
     */
    public static function hide($query, string $column, int $userId)
    {
        return $query
            ->whereNotIn($column, fn ($q) => $q->select('blocked_id')->from('user_blocks')->where('blocker_id', $userId))
            ->whereNotIn($column, fn ($q) => $q->select('blocker_id')->from('user_blocks')->where('blocked_id', $userId));
    }

    /** The same people as ids, for lists that are already loaded. */
    public static function idsHiddenFrom(int $userId): array
    {
        return DB::table('user_blocks')->where('blocker_id', $userId)->select('blocked_id as id')
            ->union(DB::table('user_blocks')->where('blocked_id', $userId)->select('blocker_id as id'))
            ->pluck('id')
            ->map(fn ($id) => (int) $id)
            ->all();
    }

    /** One of these two blocked the other. */
    public static function between(int $a, int $b): bool
    {
        return self::where(['blocker_id' => $a, 'blocked_id' => $b])->exists()
            || self::where(['blocker_id' => $b, 'blocked_id' => $a])->exists();
    }
}
