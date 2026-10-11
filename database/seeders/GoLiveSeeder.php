<?php

namespace Database\Seeders;

use App\Models\Topic;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;

/**
 * Run once before opening the app to real users:
 *
 *   php artisan db:seed --class=GoLiveSeeder
 *
 * Removes the demo data (DemoContentSeeder) and, if you choose, your
 * own test content too. It asks before doing anything.
 *
 * Always kept: admin accounts (Nova), configs, plans, topics, achievement
 * definitions, and real sponsored cards. Achievement definitions are
 * refreshed, and every config the app needs is added if it's missing
 * (existing values are never changed, except the minimum app version).
 */
class GoLiveSeeder extends Seeder
{
    private const DEMO_UID = 'dummy_%';

    private const ONLY_DEMO = 'Only the demo users and everything they made';
    private const RESET     = 'Demo users + clear ALL content and test payments (keep every account)';
    private const FRESH     = 'Demo users + clear ALL content and test payments + delete every non-admin account';

    /** First build with the secure login (pubspec build number). Older apps must update. */
    private const MIN_BUILD = 261;

    /** Everything people make or do in the app. */
    private const CONTENT_TABLES = [
        'post_topic', 'study_set_topic', 'post_images', 'post_likes', 'reports',
        'user_notifications', 'study_sessions', 'flashcard_progress', 'user_achievements',
        'flashcard_bookmarks', 'study_set_bookmarks', 'match_scores', 'speed_round_scores',
        'search_logs', 'flashcards', 'posts', 'study_sets',
    ];

    public function run(): void
    {
        $this->line('');
        $this->command?->warn('⚠️  GO LIVE: this permanently deletes data. Make a database backup first.');

        $mode = $this->command?->choice('What should be removed?', [self::ONLY_DEMO, self::RESET, self::FRESH], 0) ?? self::ONLY_DEMO;

        if ($mode === self::FRESH && !User::where('is_admin', true)->exists()) {
            $this->command?->error('No admin account found. Make yourself an admin first (users.is_admin = 1), or you lose Nova.');

            return;
        }

        if (!$this->command?->confirm("Really go ahead? ({$mode})", false)) {
            $this->command?->info('Nothing changed.');

            return;
        }

        $this->removeDemoUsers();
        $this->removeDemoLeftovers();

        if ($mode === self::RESET || $mode === self::FRESH) {
            $this->clearAllContent();
            $this->clearTestPayments();
        }
        if ($mode === self::FRESH) {
            $this->deleteNonAdminAccounts();
        }

        $this->resetIdCounters();
        $this->refreshEssentials();
        $this->clearCaches();
        $this->checklist();
    }

    // ------------------------------------------------------------------

    /** Demo accounts and everything they own (the database follows). */
    private function removeDemoUsers(): void
    {
        $ids = User::where('uid', 'like', self::DEMO_UID)->pluck('id');
        if ($ids->isEmpty()) {
            $this->command?->info('No demo users found.');

            return;
        }

        $this->deleteUsers($ids);
        $this->command?->info("Removed {$ids->count()} demo users and everything they made.");
    }

    /** Things the demo seeder made that aren't tied to a demo user. */
    private function removeDemoLeftovers(): void
    {
        // Placeholder sponsored cards (picsum photos); real ones stay.
        $ads = DB::table('sponsored_ads')->where('image', 'like', '%picsum.photos%')->delete();

        // Community topics the demo users made, now unused.
        $topics = Topic::whereNull('created_by')
            ->where('is_featured', false)
            ->whereIn('slug', ['form-4-maths', 'mock-exams', 'science-club', 'quran-revision', 'study-hacks'])
            ->whereDoesntHave('posts')
            ->whereDoesntHave('studySets')
            ->delete();

        // Demo pictures.
        $disk = Storage::disk('public');
        $disk->deleteDirectory('flashcards/demo');
        $disk->delete(array_filter($disk->files('posts'), fn ($f) => str_starts_with(basename($f), 'demo_')));
        DB::table('flashcards')->where('image_path', 'like', 'flashcards/demo/%')->update(['image_path' => null]);

        // Your sessions on demo sets (set and owner both gone now).
        DB::table('study_sessions')->whereNull('study_set_id')->whereNull('set_owner_id')->delete();

        $this->command?->info("Removed {$ads} placeholder sponsored cards, {$topics} demo topics and the demo pictures.");
    }

    /** Every post, set, like, score, badge… of every account. Accounts stay. */
    private function clearAllContent(): void
    {
        Schema::disableForeignKeyConstraints();
        foreach (self::CONTENT_TABLES as $table) {
            if (Schema::hasTable($table)) {
                DB::table($table)->truncate();
            }
        }
        Schema::enableForeignKeyConstraints();

        // Uploaded post photos and card pictures.
        $disk = Storage::disk('public');
        foreach (['posts', 'flashcards'] as $dir) {
            $disk->deleteDirectory($dir);
            $disk->makeDirectory($dir);
        }

        $this->command?->info('Cleared all posts, sets, cards, likes, progress, scores, badges, notifications and searches.');
    }

    /** Test payments and the Plus they gave. Plans stay. */
    private function clearTestPayments(): void
    {
        Schema::disableForeignKeyConstraints();
        foreach (['subscriptions', 'payments'] as $table) {
            if (Schema::hasTable($table)) {
                DB::table($table)->truncate();
            }
        }
        Schema::enableForeignKeyConstraints();

        $users = DB::table('users')->whereNotNull('premium_until')->update(['premium_until' => null]);

        $this->command?->info("Cleared test payments and subscriptions; removed Plus from {$users} accounts.");
    }

    /** Fresh start: only admins remain. */
    private function deleteNonAdminAccounts(): void
    {
        $ids = User::where(fn ($q) => $q->where('is_admin', false)->orWhereNull('is_admin'))
            ->where('uid', 'not like', 'official_%') // official Ilays accounts stay
            ->pluck('id');
        $this->deleteUsers($ids);

        // Test support messages and phones of the admins too.
        foreach (['support_reports', 'user_devices'] as $table) {
            if (Schema::hasTable($table)) {
                DB::table($table)->delete();
            }
        }

        $this->command?->info("Deleted {$ids->count()} non-admin accounts (with their payments and subscriptions).");
    }

    private function deleteUsers($ids): void
    {
        foreach ($ids->chunk(500) as $chunk) {
            DB::transaction(function () use ($chunk) {
                // Subscriptions point at payments; support rows would be
                // orphaned (SET NULL), so these go first.
                foreach (['subscriptions', 'payments', 'support_reports', 'user_devices', 'device_tokens'] as $table) {
                    if (Schema::hasTable($table)) {
                        DB::table($table)->whereIn('user_id', $chunk)->delete();
                    }
                }
                DB::table('personal_access_tokens')
                    ->where('tokenable_type', (new User)->getMorphClass())
                    ->whereIn('tokenable_id', $chunk)
                    ->delete();
                User::whereIn('id', $chunk)->delete();
            });
        }
    }

    /**
     * New rows start from the lowest free number again: 1 for an empty
     * table, otherwise right after the highest id still there (e.g. after
     * your admin account). MySQL never goes below the highest existing id,
     * so this can't clash with a row that's kept.
     */
    private function resetIdCounters(): void
    {
        if (DB::getDriverName() !== 'mysql') {
            return;
        }

        $tables = array_merge(self::CONTENT_TABLES, [
            'users', 'personal_access_tokens', 'device_tokens', 'user_devices',
            'support_reports', 'subscriptions', 'payments', 'sponsored_ads', 'topics',
        ]);

        $reset = 0;
        foreach (array_unique($tables) as $table) {
            if (!Schema::hasTable($table) || !Schema::hasColumn($table, 'id')) {
                continue;
            }
            try {
                DB::statement("ALTER TABLE `{$table}` AUTO_INCREMENT = 1");
                $reset++;
            } catch (\Throwable $e) {
                $this->command?->warn("Could not reset ids of {$table}: {$e->getMessage()}");
            }
        }

        $nextUser = (int) DB::table('users')->max('id') + 1;
        $this->command?->info("Reset id counters on {$reset} tables. Next new user gets id {$nextUser}.");
    }

    /** Make sure the things the app needs are complete. */
    private function refreshEssentials(): void
    {
        // All achievements, up to date (keeps everyone's earned badges).
        $this->call(AchievementSeeder::class);

        $this->ensureConfigs();
        $this->ensureMinimumVersion();

        if (!Schema::hasTable('plans') || !DB::table('plans')->where('is_active', true)->exists()) {
            $this->command?->warn('No active Plus plans! Add them in Nova → Plans before people try to pay.');
        }
    }

    /**
     * Every config the backend and the app read. Added only when missing,
     * so values you set in Nova are kept.
     */
    private function ensureConfigs(): void
    {
        $json = fn (array $v) => json_encode($v, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);

        $defaults = [
            ['app_name', (string) config('app.name'), "The app's name, shown on web pages, share previews, notifications and in the app."],
            ['posts_enabled', '1', 'Show posts in the app: 1 = on, 0 = off.'],
            ['sets_enabled', '1', 'Show flashcard sets in the app: 1 = on, 0 = off.'],
            ['show_ads', '1', 'AdMob ads for free users: 1 = on, 0 = off. Plus users never see ads.'],
            ['daily_reminders_enabled', '1', 'Daily study reminder push: 1 = on, 0 = off.'],
            ['daily_reminder_time', '19:00', 'When the daily reminder goes out, Somalia time (HH:MM, 24h).'],
            ['report_auto_hide_threshold', '3', 'Reports from different people that hide a post or set automatically. 0 = never.'],
            ['post_max_images', '4', 'Most photos in one post.'],
            ['post_max_topics', '3', 'Most topics on one post or set.'],
            ['topic_max_length', '30', 'Longest topic name (characters).'],
            ['auth_allow_legacy_login', '0', 'Let old app versions log in without the secure token: keep 0. Only 1 for a short transition.'],
            ['maintenance', $json([
                'enabled' => false,
                'title'   => 'Under Maintenance',
                'message' => "We're improving the app. Please try again soon.",
                'until'   => '',
            ]), 'Maintenance mode. Set "enabled": true to block the app. "until" e.g. 2026-10-11 15:00 (Somalia time).'],
            ['app_update', $json([
                'minimum_version' => (string) self::MIN_BUILD,
                'update_title'    => 'Update required',
                'update_message'  => 'A new version is available. Please update to continue.',
            ]), 'Force update: app builds below "minimum_version" (build number, e.g. 261) must update.'],
            ['support', $json([
                'email'    => 'info@kulmiss.com',
                'whatsapp' => '',
                'website'  => 'https://ilays.kulmiss.com',
            ]), 'Support contacts shown in the app (email, whatsapp with country code, website).'],
        ];

        $added = [];
        foreach ($defaults as [$key, $value, $description]) {
            if (DB::table('configs')->where('key', $key)->exists()) {
                continue;
            }
            DB::table('configs')->insert([
                'key'         => $key,
                'value'       => $value,
                'description' => $description,
                'created_at'  => now(),
                'updated_at'  => now(),
            ]);
            $added[] = $key;
        }

        $this->command?->info($added
            ? 'Added missing configs: ' . implode(', ', $added)
            : 'All configs present.');
    }

    /** Old builds (before the secure login) can't sign in: make them update. */
    private function ensureMinimumVersion(): void
    {
        $row = DB::table('configs')->where('key', 'app_update')->first();
        $payload = json_decode((string) $row?->value, true);
        if (!is_array($payload)) {
            $this->command?->warn('configs.app_update is not JSON — check it in Nova.');

            return;
        }

        $current = (int) ($payload['minimum_version'] ?? 0);
        if ($current >= self::MIN_BUILD) {
            return;
        }

        $payload['minimum_version'] = (string) self::MIN_BUILD;
        DB::table('configs')->where('key', 'app_update')->update([
            'value'      => json_encode($payload, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE),
            'updated_at' => now(),
        ]);
        $this->command?->info('Minimum app build raised to ' . self::MIN_BUILD . ' (old versions must update).');
    }

    private function clearCaches(): void
    {
        Cache::flush();
        File::cleanDirectory(storage_path('app/og'));
        $this->command?->info('Cleared caches and share pictures.');
    }

    /** What's left to do outside the database. */
    private function checklist(): void
    {
        $this->line('');
        $this->command?->info('✅ Database is ready for real users. Before launch, check:');
        foreach ([
            '.env: APP_ENV=production, APP_DEBUG=false, APP_URL=https://ilays.kulmiss.com, APP_API_KEY set',
            'Nova → Plans: active Plus plans with the right prices',
            'Nova → Configs: app_name, show_ads, support whatsapp, daily reminders',
            'Waafi webhook: php artisan waafi:register-webhook (needs WAAFI_STORE_ID + WAAFI_HPP_KEY)',
            'assetlinks.json has the Play "App signing key" SHA-256',
            'Publish app build ' . self::MIN_BUILD . ' or newer (older builds are told to update)',
            'Then add the official sets: php artisan db:seed --class=OfficialContentSeeder --force',
        ] as $item) {
            $this->line("   • {$item}");
        }
    }

    private function line(string $text): void
    {
        $this->command?->line($text);
    }
}
