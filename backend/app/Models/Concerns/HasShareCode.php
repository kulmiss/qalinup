<?php

namespace App\Models\Concerns;

use App\Models\LinkAccess;
use App\Models\UserBlock;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * Who may open a set or post, and its share link.
 *
 *   everyone          -> anybody
 *   people_with_link  -> the owner, and people who opened it with its
 *                        share code (/s/aB3xK9pQ2m), never by guessing ids
 *   just_me           -> the owner only
 *
 * People who blocked each other can't open each other's items (UserBlock).
 *
 * A model can open more doors with orSharedWith() + isSharedWith()
 * (study sets: the members of a class).
 *
 * Used by StudySet and Post (both have user_id, visible_to, share_code).
 */
trait HasShareCode
{
    public static function bootHasShareCode(): void
    {
        static::creating(function ($model) {
            if (blank($model->share_code)) {
                $model->share_code = static::newShareCode();
            }
        });
    }

    /** 10 random letters/digits with at least one letter (never looks like an id). */
    public static function newShareCode(): string
    {
        do {
            $code = Str::random(10);
        } while (ctype_digit($code) || static::withTrashed()->where('share_code', $code)->exists());

        return $code;
    }

    /** Items $userId may open: theirs, public ones, and link-only ones they opened with the link. */
    public function scopeOpenableBy(Builder $query, int $userId): Builder
    {
        $table = $this->getTable();
        $type  = $this->getMorphClass();

        return $query->where(fn ($q) => $q
            ->where("{$table}.user_id", $userId)
            ->orWhere(fn ($o) => $o
                ->notBlockedFor($userId)
                ->where(fn ($v) => $v
                    ->where("{$table}.visible_to", 'everyone')
                    ->orWhere(fn ($w) => $w
                        ->where("{$table}.visible_to", 'people_with_link')
                        ->whereExists(fn ($e) => $e->select(DB::raw(1))
                            ->from('link_accesses')
                            ->whereColumn('link_accesses.accessible_id', "{$table}.id")
                            ->where('link_accesses.accessible_type', $type)
                            ->where('link_accesses.user_id', $userId)))))
            ->when(true, fn ($w) => $this->orSharedWith($w, $userId)));
    }

    /** Leaves out items of people $userId blocked, or who blocked $userId. */
    public function scopeNotBlockedFor(Builder $query, int $userId): Builder
    {
        return UserBlock::hide($query, $this->getTable() . '.user_id', $userId);
    }

    /** Adds "or …" to who may open these items. Same rule as isSharedWith(). */
    protected function orSharedWith(Builder $query, int $userId): void
    {
    }

    protected function isSharedWith(int $userId): bool
    {
        return false;
    }

    public function isOpenableBy(int $userId): bool
    {
        return $this->isOpenWithoutSharing($userId) || $this->isSharedWith($userId);
    }

    /** By owner, visibility or link only. */
    public function isOpenWithoutSharing(int $userId): bool
    {
        return match (true) {
            $this->user_id === $userId => true,
            UserBlock::between($this->user_id, $userId) => false,
            $this->visible_to === 'everyone' => true,
            $this->visible_to === 'people_with_link' => LinkAccess::where([
                'user_id'         => $userId,
                'accessible_type' => $this->getMorphClass(),
                'accessible_id'   => $this->id,
            ])->exists(),
            default => false,
        };
    }

    /**
     * What a share link may open, by the key in the link:
     *   a share code -> public or link-only items
     *   an old numeric id link -> public items only
     */
    public function scopeSharedByKey(Builder $query, string $key): Builder
    {
        $table = $this->getTable();

        return ctype_digit($key)
            ? $query->where("{$table}.id", (int) $key)->where("{$table}.visible_to", 'everyone')
            : $query->where("{$table}.share_code", $key)->whereIn("{$table}.visible_to", ['everyone', 'people_with_link']);
    }

    /**
     * What $userId may open with the share code of a link: what the link
     * opens for everybody, and their own items (made private after sharing).
     */
    public function scopeOpenableByCode(Builder $query, string $code, int $userId): Builder
    {
        return $query->where(fn ($q) => $q
            ->where(fn ($w) => $w->sharedByKey($code)->notBlockedFor($userId))
            ->orWhere(fn ($w) => $w->where($this->getTable() . '.share_code', $code)->where($this->getTable() . '.user_id', $userId)));
    }

    /** Remember that $userId opened this with its link (no-op for public or own items). */
    public function rememberLinkAccess(int $userId): void
    {
        if ($this->visible_to !== 'people_with_link' || $this->user_id === $userId) {
            return;
        }

        LinkAccess::insertOrIgnore([
            'user_id'         => $userId,
            'accessible_type' => $this->getMorphClass(),
            'accessible_id'   => $this->id,
            'created_at'      => now(),
        ]);
    }
}
