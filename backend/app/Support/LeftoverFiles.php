<?php

namespace App\Support;

use App\Models\Flashcard;
use App\Models\Post;
use App\Models\PostImage;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Storage;

/**
 * The pictures of an account, posts or sets that are deleted for good.
 * Ask for them BEFORE the rows are gone, and remove() them after.
 */
class LeftoverFiles
{
    /** @param array<string> $cached name starts of drawn share pictures */
    private function __construct(private Collection $files, private array $cached) {}

    public static function ofUser(User $user): self
    {
        $files = self::of(
            Post::withTrashed()->where('user_id', $user->id)->pluck('id'),
            StudySet::withTrashed()->where('user_id', $user->id)->pluck('id'),
        );
        $files->files->push($user->photo);
        $files->cached[] = "user-{$user->id}-";
        if ($user->photo) {
            $files->cached[] = 'avatars/'.md5($user->photo);
        }

        return $files;
    }

    public static function of(iterable $postIds = [], iterable $setIds = []): self
    {
        $postIds = collect($postIds);
        $setIds = collect($setIds);

        return new self(
            PostImage::whereIn('post_id', $postIds)->pluck('path')
                ->concat(Post::withTrashed()->whereIn('id', $postIds)->pluck('image_path'))
                ->concat(Flashcard::whereIn('study_set_id', $setIds)->pluck('image_path')),
            $postIds->map(fn ($id) => "post-{$id}-")
                ->concat($setIds->map(fn ($id) => "set-{$id}-"))->all(),
        );
    }

    /** Never throws: a missing file must not stop the delete. */
    public function remove(): void
    {
        rescue(function () {
            // Full URLs (Google / DiceBear photos) aren't our files.
            $files = $this->files->filter(fn ($p) => $p && ! str_starts_with($p, 'http'))->unique()->values()->all();
            Storage::disk('public')->delete($files);

            foreach ($this->cached as $start) {
                foreach (glob(storage_path("app/og/{$start}*")) ?: [] as $file) {
                    @unlink($file);
                }
            }
        }, null, false);
    }
}
