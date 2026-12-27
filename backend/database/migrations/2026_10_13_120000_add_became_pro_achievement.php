<?php

use App\Models\Subscription;
use App\Services\AchievementService;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * "Became Pro" achievement: unlocked by a paid Plus subscription.
 * Users who already paid get it quietly (no push).
 */
return new class extends Migration
{
    public function up(): void
    {
        $exists = DB::table('achievements')->where('key', 'became_pro')->exists();

        DB::table('achievements')->updateOrInsert(
            ['key' => 'became_pro'],
            [
                'title'       => 'Became Pro',
                'description' => 'You went all in on your studies! Join {app} Plus.',
                'icon'        => '💎',
                'metric'      => 'plus_subscriptions',
                'goal'        => 1,
                'position'    => $exists
                    ? DB::table('achievements')->where('key', 'became_pro')->value('position')
                    : ((int) DB::table('achievements')->max('position')) + 1,
                'is_active'   => true,
                'created_at'  => now(),
                'updated_at'  => now(),
            ],
        );

        // Catch up people who are already Plus.
        $service = app(AchievementService::class);
        Subscription::where('is_trial', false)
            ->distinct()
            ->pluck('user_id')
            ->each(fn ($userId) => $service->check((int) $userId, ['plus_subscriptions'], true));
    }

    public function down(): void
    {
        DB::table('achievements')->where('key', 'became_pro')->delete();
    }
};
