<?php

namespace App\Http\Controllers;

use App\Models\Config;
use App\Models\User;
use App\Support\ShareCards;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class UserShareController extends Controller
{
    /**
     * Public page for a shared profile, with a preview picture.
     * GET /u/{id}
     */
    public function show(Request $request, $id)
    {
        // Hidden users (admins) don't have public profiles.
        $user = User::select('id', 'name', 'photo', 'premium_until')
            ->visibleToPublic()
            ->find($id);

        if (!$user) {
            abort(404);
        }

        Log::info('[USER_SHARE] Shared profile opened', ['user_id' => $user->id, 'ip' => $request->ip()]);

        $brand = Config::appName();
        $card  = ShareCards::user($user);

        return view('share.user', [
            'user'        => $user,
            'setsCount'   => $card['sets'],
            'postsCount'  => $card['posts'],
            'brand'       => $brand,
            'title'       => "{$user->name} on {$brand}",
            'description' => "Study {$user->name}'s {$card['sets']} flashcard " . ($card['sets'] === 1 ? 'set' : 'sets') . " on {$brand}",
            'url'         => url("/u/{$user->id}"),
            'path'        => "u/{$user->id}",
            'image'       => ShareCards::url('user', $user->id, $card),
            'imageAlt'    => $user->name,
            'ogType'      => 'profile',
            'openLabel'   => 'Open profile in the app',
            'package'     => config('app.android_package'),
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}
