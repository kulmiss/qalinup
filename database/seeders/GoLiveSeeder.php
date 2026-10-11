<?php

namespace Database\Seeders;

use App\Models\Config;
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
 * refreshed so they're complete.
 */
class GoLiveSeeder extends Seeder
{
    private const DEMO_UID = 'dummy_%';

    private const ONLY_DEMO = 'Only the demo users and everything they made';
    private const RESET     = 'Demo users + clear ALL content (keep every account)';
    private const FRESH     = 'Demo users + clear ALL content + delete every non-admin account';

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
        }
        if ($mode === self::FRESH) {
            $this->deleteNonAdminAccounts();
        }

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

    /** Make sure the things the app needs are complete. */
    private function refreshEssentials(): void
    {
        // All achievements, up to date (keeps everyone's earned badges).
        $this->call(AchievementSeeder::class);

        if (!Schema::hasTable('plans') || !DB::table('plans')->where('is_active', true)->exists()) {
            $this->command?->warn('No active Plus plans! Add them in Nova → Plans before people try to pay.');
        }
        if (!Config::get('app_name')) {
            $this->command?->warn('No app_name in configs. Run php artisan migrate.');
        }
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
            '.env: APP_ENV=production, APP_DEBUG=false, APP_URL=https://ilays.kulmiss.com',
            'Cron: * * * * * php artisan schedule:run (daily reminders, image cleanup)',
            'php artisan config:cache && php artisan route:cache',
            'Android: real AdMob app id in AndroidManifest.xml (it is the TEST id now)',
            'assetlinks.json has the Play "App signing key" SHA-256',
            'Nova → Configs: app_name, daily reminders, posts/sets switches',
            'Then add the official sets: php artisan db:seed --class=OfficialContentSeeder',
        ] as $item) {
            $this->line("   • {$item}");
        }
    }

    private function line(string $text): void
    {
        $this->command?->line($text);
    }
}
