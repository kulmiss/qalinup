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
     * GET /p/{id}
     */
    public function show(Request $request, $id)
    {
        // Public and "anyone with link" posts only; never "only me",
        // deleted, or from hidden (admin) authors.
        $post = Post::with('user:id,name,photo')
            ->withCount('likes')
            ->where('visible_to', '!=', 'just_me')
            ->fromVisibleAuthors()
            ->find($id);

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
            'url'         => url("/p/{$post->id}"),
            'path'        => "p/{$post->id}",
            'image'       => ShareCards::url('post', $post->id, ShareCards::post($post)),
            'imageAlt'    => "Post by {$name}",
            'ogType'      => 'article',
            'openLabel'   => 'See it in the app',
            'package'     => config('app.android_package'),
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}
