<?php

namespace App\Models;

use App\Models\Concerns\HasShareCode;
use App\Support\LeftoverFiles;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class Post extends Model
{
    use HasShareCode, SoftDeletes;

    protected $fillable = ['user_id', 'body', 'image_path', 'visible_to'];

    protected $appends = ['image_url'];

    // image_path must stay visible — the app builds the URL from it.
    protected $hidden = ['auto_hidden_at'];

    /** Photos and topics come with every post automatically. */
    protected $with = ['images', 'topics'];

    protected $casts = [
        'auto_hidden_at' => 'datetime',
    ];

    // ---------------- Relations ----------------

    protected static function booted(): void
    {
        // Back in the app, so no longer "hidden by reports": if its author
        // deletes it later, closing old reports must not bring it back.
        static::restoring(function (Post $item) {
            $item->auto_hidden_at = null;
        });

        // Deleted for good (admin panel): its pictures must go too.
        static::forceDeleting(function (Post $post) {
            $files = LeftoverFiles::of(postIds: [$post->id]);
            DB::afterCommit(fn () => $files->remove());
        });
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function images()
    {
        return $this->hasMany(PostImage::class)->orderBy('position');
    }

    public function topics()
    {
        return $this->belongsToMany(Topic::class);
    }

    public function likes()
    {
        return $this->hasMany(PostLike::class);
    }

    public function reports()
    {
        return $this->morphMany(Report::class, 'reportable');
    }

    // ---------------- Scopes ----------------

    /** Only content whose author isn't hidden (e.g. admins). */
    public function scopeFromVisibleAuthors($query)
    {
        return $query->whereHas('user', fn($q) => $q->visibleToPublic());
    }

    /** Adds likes_count and liked_by_me (for the given viewer) to each post. */
    public function scopeWithLikeInfo($query, int $viewerId)
    {
        return $query
            ->withCount('likes')
            ->withExists(['likes as liked_by_me' => fn($q) => $q->where('user_id', $viewerId)]);
    }

    // ---------------- Accessors ----------------

    /** Full URL of the first photo (legacy single-image field). */
    public function getImageUrlAttribute(): ?string
    {
        if (!$this->image_path) {
            return null;
        }

        /** @var \Illuminate\Filesystem\FilesystemAdapter $disk */
        $disk = Storage::disk('public');

        return $disk->url($this->image_path);
    }
}
