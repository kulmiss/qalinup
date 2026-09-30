<?php

use App\Models\Post;
use App\Models\PostLike;
use App\Models\User;
use App\Models\UserNotification;
use App\Services\PushService;
use Illuminate\Support\Str;

$me = 243; // your account (the phone that should buzz)

$post = Post::where('user_id', $me)->latest()->first();
if (!$post) {
    echo "User {$me} has no posts — create one in the app first.\n";
    return;
}

// Any demo user plays the "liker".
$liker = User::where('uid', 'like', 'dummy_%')->inRandomOrder()->first();

PostLike::firstOrCreate(['post_id' => $post->id, 'user_id' => $liker->id]);

UserNotification::updateOrCreate(
    ['user_id' => $me, 'actor_id' => $liker->id, 'type' => 'post_like', 'post_id' => $post->id],
    ['read_at' => null],
);

app(PushService::class)->toUser(
    $me,
    "{$liker->name} liked your post",
    $post->body ? Str::limit($post->body, 60) : 'your photo',
    ['type' => 'post_like', 'post_id' => $post->id],
);

echo "{$liker->name} liked your post #{$post->id} — check the phone.\n";