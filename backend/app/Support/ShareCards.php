<?php

namespace App\Support;

use App\Models\Config;
use App\Models\Post;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Support\Facades\Storage;

/**
 * What goes on each shared link's preview picture, and its URL.
 * The URL carries a short fingerprint (?v=) of the content, so WhatsApp
 * and friends fetch a new picture when the set/post/profile changes.
 */
class ShareCards
{
    /** Bump to redraw every picture (e.g. after a design change). */
    public const VERSION = 2;

    public static function set(StudySet $set): array
    {
        $first = $set->flashcards()->orderBy('position')->first(['term', 'definition']);

        return [
            'title'      => $set->title,
            'count'      => (int) ($set->flashcards_count ?? $set->flashcards()->count()),
            'author'     => $set->user?->name,
            'topic'      => $set->topics->first()?->name,
            'term'       => $first?->term,
            'definition' => $first?->definition,
        ];
    }

    public static function post(Post $post): array
    {
        $photo = $post->images->first()?->path ?? $post->image_path;

        return [
            'author' => $post->user?->name,
            'text'   => $post->body,
            'photo'  => $photo,
            'avatar' => $post->user?->photo,
            'likes'  => (int) ($post->likes_count ?? $post->likes()->count()),
        ];
    }

    public static function user(User $user): array
    {
        return [
            'name'    => $user->name,
            'avatar'  => $user->photo,
            'sets'    => StudySet::where('user_id', $user->id)->where('visible_to', 'everyone')->count(),
            'posts'   => Post::where('user_id', $user->id)->where('visible_to', 'everyone')->count(),
            'premium' => (bool) $user->is_premium,
        ];
    }

    /** Short fingerprint of the picture's content. */
    public static function sig(array $data): string
    {
        return substr(md5(json_encode($data) . '|' . self::VERSION . '|' . Config::appName()), 0, 10);
    }

    /** Absolute URL of the picture: set/post by share code, user by id. */
    public static function url(string $type, int|string $key, array $data): string
    {
        return url("/og/{$type}/{$key}.jpg") . '?v=' . self::sig($data);
    }

    /** Absolute URL of the app's own picture. */
    public static function appUrl(): string
    {
        return url('/og/app.jpg') . '?v=' . self::sig(['app']);
    }

    /**
     * Stored photo path or full URL -> a full URL for web pages.
     */
    public static function publicUrl(?string $path): ?string
    {
        if (!$path) {
            return null;
        }
        if (str_starts_with($path, 'http://') || str_starts_with($path, 'https://')) {
            return $path;
        }

        return url('storage/' . ltrim($path, '/'));
    }

    /** Stored photo path (public disk) -> local file, if it exists. */
    public static function localFile(?string $path): ?string
    {
        if (!$path || str_starts_with($path, 'http')) {
            return null;
        }
        $file = Storage::disk('public')->path(ltrim($path, '/'));

        return is_file($file) ? $file : null;
    }
}
