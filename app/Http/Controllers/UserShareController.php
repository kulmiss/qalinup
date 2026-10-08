<?php

namespace App\Http\Controllers;

use App\Models\Post;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class UserShareController extends Controller
{
    /**
     * Public web page for a shared profile, with Open Graph tags so
     * WhatsApp / Facebook / Telegram show a rich preview.
     * GET /u/{id}
     */
    public function show(Request $request, $id)
    {
        $user = User::select('id', 'name', 'photo')->find($id);

        if (!$user) {
            abort(404);
        }

        Log::info('[USER_SHARE] Shared profile opened', [
            'user_id' => $user->id,
            'ip'      => $request->ip(),
        ]);

        $postsCount = Post::where('user_id', $user->id)
            ->where('visible_to', '!=', 'just_me')
            ->count();

        $photo = $user->photo;
        if ($photo && !Str::startsWith($photo, ['http://', 'https://'])) {
            $photo = url('storage/' . $photo);
        }

        return view('share.user', [
            'user'        => $user,
            'title'       => "{$user->name} on Ilays",
            'description' => "See {$user->name}'s flashcard sets and {$postsCount} posts on Ilays",
            'image'       => $photo,
            'url'         => url("/u/{$user->id}"),
            'path'        => "u/{$user->id}",
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}