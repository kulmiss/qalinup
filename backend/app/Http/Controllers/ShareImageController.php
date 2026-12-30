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
 *   GET /og/{set|post}/{share code}.jpg   (an old numeric id: public items only)
 *   GET /og/user/{id}.jpg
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

    public function show(string $type, string $key)
    {
        [$data, $draw, $id] = match ($type) {
            'set'  => $this->set($key),
            'post' => $this->post($key),
            'user' => ctype_digit($key) ? $this->user((int) $key) : [null, null, null],
            default => [null, null, null],
        };

        if ($data === null) {
            return $this->app();
        }

        // Stored by id, so deleting an account can still find its pictures.
        return $this->serve("{$type}-{$id}", $draw, ShareCards::sig($data));
    }

    // ------------------------------------------------------------------

    private function set(string $key): array
    {
        $set = StudySet::with('user:id,name')
            ->withCount('flashcards')
            ->sharedByKey($key)
            ->fromVisibleAuthors()
            ->first();
        if (!$set) {
            return [null, null, null];
        }
        $data = ShareCards::set($set);

        return [$data, fn(ShareImage $img) => $img->set($data), $set->id];
    }

    private function post(string $key): array
    {
        $post = Post::with('user:id,name,photo')
            ->withCount('likes')
            ->sharedByKey($key)
            ->fromVisibleAuthors()
            ->first();
        if (!$post) {
            return [null, null, null];
        }
        $data = ShareCards::post($post);

        return [$data, fn(ShareImage $img) => $img->post([
            ...$data,
            'photo'  => ShareCards::localFile($data['photo']),
            'avatar' => $this->avatarFile($data['avatar']),
        ]), $post->id];
    }

    private function user(int $id): array
    {
        $user = User::select('id', 'name', 'photo', 'premium_until')->visibleToPublic()->find($id);
        if (!$user) {
            return [null, null, null];
        }
        $data = ShareCards::user($user);

        return [$data, fn(ShareImage $img) => $img->user([
            ...$data,
            'avatar' => $this->avatarFile($data['avatar']),
        ]), $user->id];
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
                $jpeg = $draw(new ShareImage(Config::appName()));

                self::save($file, $jpeg);

                // Old versions of this picture are no longer needed.
                foreach (glob("{$dir}/{$name}-*.jpg") ?: [] as $old) {
                    if ($old !== $file) {
                        @unlink($old);
                    }
                }
            } catch (\Throwable $e) {
                Log::warning('[SHARE_IMAGE] Drawing failed', ['name' => $name, 'error' => $e->getMessage()]);

                return $this->send(resource_path('og/fallback.jpg'));
            }
        }

        return $this->send($file);
    }

    /**
     * Many people open a new link at the same moment: the file appears at
     * once, never half written, and one that's there already stays.
     */
    private static function save(string $file, string $bytes): void
    {
        if (is_file($file)) {
            return;
        }
        File::ensureDirectoryExists(dirname($file));

        $temp = $file . '.' . bin2hex(random_bytes(4));
        if (@file_put_contents($temp, $bytes) !== strlen($bytes)) {
            @unlink($temp);
            throw new \RuntimeException('Disk full?');
        }
        rename($temp, $file);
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
                self::save($file, $res->body());

                return $file;
            }
        } catch (\Throwable $e) {
            Log::debug('[SHARE_IMAGE] Avatar download failed', ['error' => $e->getMessage()]);
        }

        return null;
    }
}
