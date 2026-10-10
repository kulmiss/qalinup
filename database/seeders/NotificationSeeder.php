<?php

namespace Database\Seeders;

use App\Models\Achievement;
use App\Models\Post;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

/**
 * Dummy notifications for testing the Notifications screen:
 * "X liked your post" and "You unlocked …" rows, some read, some unread,
 * spread over the last 7 days.
 *
 *   php artisan db:seed --class=NotificationSeeder
 *
 * Only for one user:
 *   NOTIFY_EMAIL=you@gmail.com php artisan db:seed --class=NotificationSeeder
 *   (PowerShell: $env:NOTIFY_EMAIL="you@gmail.com"; php artisan db:seed --class=NotificationSeeder)
 *
 * Without NOTIFY_EMAIL it seeds every real user (not the "dummy_" demo
 * users). No push notifications are sent. Safe to re-run: duplicates
 * are skipped.
 */
class NotificationSeeder extends Seeder
{
    private const LIKES_PER_USER = 15;
    private const ACHIEVEMENTS_PER_USER = 3;
    private const UNREAD_SHARE = 0.5; // about half stay unread

    public function run(): void
    {
        $email = env('NOTIFY_EMAIL');

        $targets = User::query()
            ->when($email, fn ($q) => $q->where('email', $email))
            ->when(! $email, fn ($q) => $q->where(fn ($w) => $w->whereNull('uid')->orWhere('uid', 'not like', 'dummy_%')))
            ->get(['id', 'name']);

        if ($targets->isEmpty()) {
            $this->command?->warn($email ? "No user with email {$email}." : 'No users found.');
            return;
        }

        $achievementIds = Achievement::where('is_active', true)->pluck('id');
        $total = 0;

        foreach ($targets as $user) {
            $rows = [
                ...$this->likeRows($user),
                ...$this->achievementRows($user, $achievementIds),
            ];

            // Unique (user, actor, type, post): re-runs just skip repeats.
            $total += DB::table('user_notifications')->insertOrIgnore($rows);
        }

        $this->command?->info("Added {$total} notifications for {$targets->count()} user(s).");
    }

    /** "X liked your post" from random other people. */
    private function likeRows(User $user): array
    {
        // Their own posts; if they have none, any public post.
        $postIds = Post::where('user_id', $user->id)->pluck('id');
        if ($postIds->isEmpty()) {
            $postIds = Post::where('visible_to', 'everyone')->inRandomOrder()->limit(5)->pluck('id');
        }

        $actorIds = User::where('id', '!=', $user->id)
            ->inRandomOrder()
            ->limit(self::LIKES_PER_USER)
            ->pluck('id');

        if ($postIds->isEmpty() || $actorIds->isEmpty()) {
            return [];
        }

        return $actorIds->map(fn ($actorId) => $this->row(
            $user->id,
            type: 'post_like',
            actorId: $actorId,
            postId: $postIds->random(),
        ))->all();
    }

    /** "You unlocked …" badges (no actor). */
    private function achievementRows(User $user, $achievementIds): array
    {
        if ($achievementIds->isEmpty()) {
            return [];
        }

        return $achievementIds
            ->shuffle()
            ->take(self::ACHIEVEMENTS_PER_USER)
            ->map(fn ($id) => $this->row($user->id, type: 'achievement', achievementId: $id))
            ->all();
    }

    private function row(
        int $userId,
        string $type,
        ?int $actorId = null,
        ?int $postId = null,
        ?int $achievementId = null,
    ): array {
        $at = now()->subMinutes(random_int(5, 60 * 24 * 7));
        $unread = mt_rand() / mt_getrandmax() < self::UNREAD_SHARE;

        return [
            'user_id'        => $userId,
            'actor_id'       => $actorId,
            'type'           => $type,
            'post_id'        => $postId,
            'achievement_id' => $achievementId,
            'read_at'        => $unread ? null : $at->copy()->addMinutes(random_int(1, 120)),
            'created_at'     => $at,
            'updated_at'     => $at,
        ];
    }
}
