<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

/**
 * Every config the backend and the app read. A row is added only when
 * it's missing, so values you changed in Nova are never overwritten.
 *
 *   php artisan db:seed --class=ConfigSeeder --force
 */
class ConfigSeeder extends Seeder
{
    /** First app build with the secure login. Older builds must update. */
    public const MIN_BUILD = 261;

    public function run(): void
    {
        $added = [];

        foreach ($this->defaults() as [$key, $value, $description]) {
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

        $this->ensureMinimumVersion();

        $this->command?->info($added ? 'Configs added: ' . implode(', ', $added) : 'Configs: all present.');
    }

    private function defaults(): array
    {
        $json = fn (array $v) => json_encode($v, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);

        return [
            ['app_name', 'QalinUp', "The app's name, shown on web pages, share previews, notifications and in the app."],
            ['play_store_live', '0', 'Website: 1 = the buttons open Google Play, 0 = they say "Coming soon on Google Play". Set to 1 after the release.'],
            ['posts_enabled', '1', 'Show posts in the app: 1 = on, 0 = off.'],
            ['sets_enabled', '1', 'Show flashcard sets in the app: 1 = on, 0 = off.'],
            ['show_ads', '1', 'AdMob ads for free users: 1 = on, 0 = off. Plus users never see ads.'],
            ['daily_reminders_enabled', '1', 'Daily study reminder push: 1 = on, 0 = off.'],
            ['daily_reminder_time', '19:00', 'When the daily reminder goes out, Somalia time (HH:MM, 24h).'],
            ['report_auto_hide_threshold', '3', 'Reports from different people that hide a post or set automatically. 0 = never.'],
            ['post_max_images', '4', 'Most photos in one post.'],
            ['post_max_topics', '3', 'Most topics on one post or set.'],
            ['topic_max_length', '30', 'Longest topic name (characters).'],
            ['maintenance', $json([
                'enabled' => false,
                'title'   => 'Under Maintenance',
                'message' => "We're improving the app. Please try again soon.",
                'title_so'   => 'Dayactir ayaa socda',
                'message_so' => 'App-ka ayaan hagaajinaynaa. Fadlan dhawaan isku day mar kale.',
                'until'   => '',
            ]), 'Maintenance mode. Set "enabled": true to block the app. "title_so" / "message_so" are shown to Somali users. "until" e.g. 2026-10-11 15:00 (Somalia time).'],
            ['app_update', $json([
                'minimum_version' => (string) self::MIN_BUILD,
                'update_title'    => 'Update required',
                'update_message'  => 'A new version is available. Please update to continue.',
                'update_title_so'   => 'Cusbooneysiin ayaa loo baahan yahay',
                'update_message_so' => 'Nooc cusub ayaa diyaar ah. Fadlan cusbooneysii si aad u sii wadato.',
            ]), 'Force update: app builds below "minimum_version" (build number, e.g. 261) must update. "*_so" texts are shown to Somali users.'],
            ['support', $json([
                'email'    => 'info@kulmiss.com',
                'whatsapp' => '',
                'website'  => 'https://ilays.kulmiss.com',
            ]), 'Support contacts shown in the app (email, whatsapp with country code, website).'],
        ];
    }

    /** Never let builds older than MIN_BUILD in: they can't log in anymore. */
    private function ensureMinimumVersion(): void
    {
        $value = DB::table('configs')->where('key', 'app_update')->value('value');
        $payload = json_decode((string) $value, true);
        if (!is_array($payload) || (int) ($payload['minimum_version'] ?? 0) >= self::MIN_BUILD) {
            return;
        }

        $payload['minimum_version'] = (string) self::MIN_BUILD;
        DB::table('configs')->where('key', 'app_update')->update([
            'value'      => json_encode($payload, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE),
            'updated_at' => now(),
        ]);
    }
}
