<?php

namespace App\Http\Controllers;

use App\Models\Post;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class PostShareController extends Controller
{
    /**
     * Public web page for a shared post, with Open Graph tags so
     * WhatsApp / Facebook / Telegram show a rich preview.
     * GET /p/{id}
     */
    public function show(Request $request, $id)
    {
        // Public and "anyone with link" posts only; never "only me",
        // deleted, or from hidden (admin) authors.
        $post = Post::with('user:id,name,photo')
            ->where('visible_to', '!=', 'just_me')
            ->fromVisibleAuthors()
            ->find($id);

        if (!$post) {
            abort(404);
        }

        Log::info('[POST_SHARE] Shared post opened', [
            'post_id' => $post->id,
            'ip'      => $request->ip(),
        ]);

        $name  = $post->user?->name ?? 'Someone';
        $body  = trim((string) $post->body);

        return view('share.post', [
            'post'        => $post,
            'name'        => $name,
            'title'       => "{$name} on Ilays",
            'description' => $body !== '' ? Str::limit($body, 160) : 'See this post on Ilays',
            // Absolute URL from the current host, so previews work on ngrok too.
            'image'       => $post->image_path ? url('storage/' . $post->image_path) : null,
            'url'         => url("/p/{$post->id}"),
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}