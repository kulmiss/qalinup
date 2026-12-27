<?php

namespace App\Http\Controllers;

use App\Models\Config;
use App\Models\Post;
use App\Support\ShareCards;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class PostShareController extends Controller
{
    /**
     * Public page for a shared post, with a preview picture.
     * GET /p/{code}
     *
     * {code} is the post's random share code. Old links with the numeric
     * id still work, but only for public posts.
     */
    public function show(Request $request, string $key)
    {
        // Never "only me", deleted, or from hidden (admin) authors.
        $post = Post::with('user:id,name,photo')
            ->withCount('likes')
            ->sharedByKey($key)
            ->fromVisibleAuthors()
            ->first();

        if (!$post) {
            abort(404);
        }

        Log::info('[POST_SHARE] Shared post opened', ['post_id' => $post->id, 'ip' => $request->ip()]);

        $brand = Config::appName();
        $name  = $post->user?->name ?? 'Someone';
        $body  = trim((string) $post->body);

        $photos = $post->images->pluck('path')
            ->whenEmpty(fn($c) => $post->image_path ? $c->push($post->image_path) : $c)
            ->map(fn($p) => ShareCards::publicUrl($p))
            ->all();

        return view('share.post', [
            'post'        => $post,
            'name'        => $name,
            'avatar'      => ShareCards::publicUrl($post->user?->photo),
            'photos'      => $photos,
            'brand'       => $brand,
            'title'       => "{$name} on {$brand}",
            'description' => $body !== '' ? Str::limit($body, 160) : "See this post on {$brand}",
            'url'         => url("/p/{$post->share_code}"),
            'path'        => "p/{$post->share_code}",
            'image'       => ShareCards::url('post', $post->share_code, ShareCards::post($post)),
            'imageAlt'    => "Post by {$name}",
            'ogType'      => 'article',
            'openLabel'   => 'See it in the app',
            'package'     => config('app.android_package'),
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}
