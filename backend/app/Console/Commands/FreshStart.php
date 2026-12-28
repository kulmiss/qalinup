<?php

namespace App\Console\Commands;

use Database\Seeders\AchievementSeeder;
use Database\Seeders\AdminSeeder;
use Database\Seeders\ConfigSeeder;
use Database\Seeders\OfficialContentSeeder;
use Database\Seeders\PlanSeeder;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;

/**
 * Wipe the WHOLE database and start again from id 1, keeping only what
 * you set up by hand:
 *
 *   php artisan app:fresh-start
 *
 * Kept (copied out first, put back after): admin accounts (same Nova
 * login), every config row, Plus plans and real sponsored cards.
 * Then: all migrations from scratch, missing configs, achievements and
 * the official content. Uploaded post/card pictures are deleted.
 *
 * A copy of what was kept is saved in storage/app/fresh-start-*.json.
 */
class FreshStart extends Command
{
    protected $signature = 'app:fresh-start';

    protected $description = 'Delete everything, run all migrations fresh, and seed admin, configs, plans, achievements and official content';

    public function handle(): int
    {
        $this->warn('⚠️  This DELETES THE WHOLE DATABASE: every user, set, post, payment and subscription.');
        $this->warn('   Kept: admin accounts, configs, plans and sponsored cards. Make a backup first (mysqldump).');

        if ($this->ask('Type DELETE to continue') !== 'DELETE') {
            $this->info('Nothing changed.');

            return self::SUCCESS;
        }

        // 1. Copy out what we keep.
        $keep = [
            'admins'  => $this->rows('users', fn ($q) => $q->where('is_admin', true), ['name', 'email', 'password', 'uid', 'photo', 'status']),
            'configs' => $this->rows('configs', null, ['key', 'value', 'description']),
            'plans'   => $this->rows('plans', null, ['name', 'price', 'days', 'trial_days', 'is_active']),
            'ads'     => $this->rows('sponsored_ads', fn ($q) => $q->where('image', 'not like', '%picsum.photos%')->orWhereNull('image'),
                ['advertiser', 'logo', 'title', 'title_so', 'body', 'body_so', 'image', 'cta_label', 'cta_label_so', 'url', 'active', 'priority', 'starts_at', 'ends_at']),
        ];

        $file = storage_path('app/fresh-start-' . now()->format('Y-m-d-His') . '.json');
        File::put($file, json_encode($keep, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
        $this->info(sprintf(
            'Saved %d admins, %d configs, %d plans, %d sponsored cards to %s',
            count($keep['admins']), count($keep['configs']), count($keep['plans']), count($keep['ads']), basename($file),
        ));

        // 2. Drop every table and run all migrations again (ids start at 1).
        $this->call('migrate:fresh', ['--force' => true]);

        // 3. Put back what we kept.
        $now = now();
        foreach ($keep['admins'] as $admin) {
            // Inserted as-is: the password is already hashed (same login).
            DB::table('users')->insert($admin + ['is_admin' => true, 'created_at' => $now, 'updated_at' => $now]);
        }
        foreach ($keep['configs'] as $config) {
            DB::table('configs')->updateOrInsert(['key' => $config['key']], $config + ['created_at' => $now, 'updated_at' => $now]);
        }
        foreach ($keep['plans'] as $plan) {
            DB::table('plans')->insert($plan + ['created_at' => $now, 'updated_at' => $now]);
        }
        foreach ($keep['ads'] as $ad) {
            DB::table('sponsored_ads')->insert($ad + ['created_at' => $now, 'updated_at' => $now]);
        }

        // 4. Old uploads and cached pictures.
        $disk = Storage::disk('public');
        foreach (['posts', 'flashcards'] as $dir) {
            $disk->deleteDirectory($dir);
            $disk->makeDirectory($dir);
        }
        File::cleanDirectory(storage_path('app/og'));

        // 5. Fill in the rest.
        $this->call('db:seed', ['--class' => AdminSeeder::class, '--force' => true]);     // only if no admin was kept
        $this->call('db:seed', ['--class' => ConfigSeeder::class, '--force' => true]);    // missing configs only
        $this->call('db:seed', ['--class' => PlanSeeder::class, '--force' => true]);      // only if no plans were kept
        $this->call('db:seed', ['--class' => AchievementSeeder::class, '--force' => true]);
        $this->call('db:seed', ['--class' => OfficialContentSeeder::class, '--force' => true]);

        Cache::flush();

        $this->newLine();
        $this->info('✅ Fresh database ready. Next user gets id ' . ((int) DB::table('users')->max('id') + 1) . '.');
        $this->line('   • Log in to Nova again (/admin) and check Plans, Configs and Sponsored ads.');
        $this->line('   • Everyone (you too) must log in again in the app.');

        return self::SUCCESS;
    }

    /** Rows of a table as arrays, only the given columns that exist. */
    private function rows(string $table, ?callable $where, array $columns): array
    {
        if (!Schema::hasTable($table)) {
            return [];
        }

        $columns = array_values(array_filter($columns, fn ($c) => Schema::hasColumn($table, $c)));

        return DB::table($table)
            ->when($where, $where)
            ->orderBy('id')
            ->get($columns)
            ->map(fn ($row) => (array) $row)
            ->all();
    }
}
