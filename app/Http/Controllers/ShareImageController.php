<?php

namespace App\Http\Controllers;

use App\Models\Config;
use App\Models\Post;
use App\Models\StudySet;
use App\Models\User;
use App\Support\ShareCards;
use App\Support\ShareImage;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * Preview pictures for shared links (og:image).
 *   GET /og/app.jpg
 *   GET /og/{set|post|user}/{id}.jpg
 *
 * Drawn once and kept in storage/app/og; drawn again only when the
 * content changes. Private or missing items get the app picture, so
 * nothing private leaks into a preview.
 */
class ShareImageController extends Controller
{
    public function app()
    {
        return $this->serve('app', fn(ShareImage $img) => $img->app(), ShareCards::sig(['app']));
    }

    public function show(string $type, int $id)
    {
        [$data, $draw] = match ($type) {
            'set'  => $this->set($id),
            'post' => $this->post($id),
            'user' => $this->user($id),
            default => [null, null],
        };

        if ($data === null) {
            return $this->app();
        }

        return $this->serve("{$type}-{$id}", $draw, ShareCards::sig($data));
    }

    // ------------------------------------------------------------------

    private function set(int $id): array
    {
        $set = StudySet::with('user:id,name')
            ->withCount('flashcards')
            ->where('visible_to', '!=', 'just_me')
            ->fromVisibleAuthors()
            ->find($id);
        if (!$set) {
            return [null, null];
        }
        $data = ShareCards::set($set);

        return [$data, fn(ShareImage $img) => $img->set($data)];
    }

    private function post(int $id): array
    {
        $post = Post::with('user:id,name,photo')
            ->withCount('likes')
            ->where('visible_to', '!=', 'just_me')
            ->fromVisibleAuthors()
            ->find($id);
        if (!$post) {
            return [null, null];
        }
        $data = ShareCards::post($post);

        return [$data, fn(ShareImage $img) => $img->post([
            ...$data,
            'photo'  => ShareCards::localFile($data['photo']),
            'avatar' => $this->avatarFile($data['avatar']),
        ])];
    }

    private function user(int $id): array
    {
        $user = User::select('id', 'name', 'photo', 'premium_until')->visibleToPublic()->find($id);
        if (!$user) {
            return [null, null];
        }
        $data = ShareCards::user($user);

        return [$data, fn(ShareImage $img) => $img->user([
            ...$data,
            'avatar' => $this->avatarFile($data['avatar']),
        ])];
    }

    /** Draw (if not already drawn) and send the JPEG. */
    private function serve(string $name, callable $draw, string $sig)
    {
        $dir = storage_path('app/og');
        $file = "{$dir}/{$name}-{$sig}.jpg";

        if (!is_file($file)) {
            if (!ShareImage::supported()) {
                // No GD on this server: the ready-made app picture.
                return $this->send(resource_path('og/fallback.jpg'));
            }

            try {
                File::ensureDirectoryExists($dir);
                $jpeg = $draw(new ShareImage(Config::appName()));
                // Old versions of this picture are no longer needed.
                foreach (glob("{$dir}/{$name}-*.jpg") ?: [] as $old) {
                    @unlink($old);
                }
                file_put_contents($file, $jpeg, LOCK_EX);
            } catch (\Throwable $e) {
                Log::warning('[SHARE_IMAGE] Drawing failed', ['name' => $name, 'error' => $e->getMessage()]);

                return $this->send(resource_path('og/fallback.jpg'));
            }
        }

        return $this->send($file);
    }

    private function send(string $file)
    {
        return response()->file($file, [
            'Content-Type'  => 'image/jpeg',
            'Cache-Control' => 'public, max-age=604800',
        ]);
    }

    /**
     * Avatar as a local file: uploaded ones are already on disk; Google
     * photos (full URLs) are downloaded once and kept.
     */
    private function avatarFile(?string $photo): ?string
    {
        if (!$photo) {
            return null;
        }
        if (!str_starts_with($photo, 'http')) {
            return ShareCards::localFile($photo);
        }

        // Only download from known avatar hosts over https (never internal URLs).
        $host = strtolower((string) parse_url($photo, PHP_URL_HOST));
        $allowed = str_ends_with($host, '.googleusercontent.com') || $host === 'api.dicebear.com';
        if (!str_starts_with($photo, 'https://') || !$allowed) {
            return null;
        }

        $file = storage_path('app/og/avatars/' . md5($photo) . '.img');
        if (is_file($file)) {
            return $file;
        }

        try {
            $res = Http::timeout(4)->withOptions(['allow_redirects' => false])->get($photo);
            if ($res->successful() && strlen($res->body()) < 5 * 1024 * 1024) {
                File::ensureDirectoryExists(dirname($file));
                file_put_contents($file, $res->body());

                return $file;
            }
        } catch (\Throwable $e) {
            Log::debug('[SHARE_IMAGE] Avatar download failed', ['error' => $e->getMessage()]);
        }

        return null;
    }
}
