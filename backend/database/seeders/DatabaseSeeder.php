<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

/**
 * Everything a brand-new database needs to run the app:
 *
 *   php artisan migrate:fresh --seed --force
 *
 * (or, to keep your current admin, configs, plans and ads:
 *  php artisan app:fresh-start)
 */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            AdminSeeder::class,           // Nova login
            ConfigSeeder::class,          // app settings (before official content: app_name)
            PlanSeeder::class,            // Plus plans
            AchievementSeeder::class,     // all badges
            OfficialContentSeeder::class, // official accounts, starter sets and posts
        ]);
    }
}
