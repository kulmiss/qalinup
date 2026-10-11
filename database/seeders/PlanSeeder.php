<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

/**
 * Plus plans. Only runs when there are no plans yet, so prices you set
 * in Nova are never changed. Edit the prices below before the first run,
 * or change them later in Nova → Plans.
 *
 *   php artisan db:seed --class=PlanSeeder --force
 */
class PlanSeeder extends Seeder
{
    /** [name, price (USD), days, trial_days] */
    private const PLANS = [
        ['Monthly', 0.99, 30, 0],
        ['Yearly', 7.99, 365, 0],
    ];

    public function run(): void
    {
        if (DB::table('plans')->exists()) {
            $this->command?->info('Plans: already set (' . DB::table('plans')->count() . ').');

            return;
        }

        foreach (self::PLANS as [$name, $price, $days, $trial]) {
            DB::table('plans')->insert([
                'name'       => $name,
                'price'      => $price,
                'days'       => $days,
                'trial_days' => $trial,
                'is_active'  => true,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }

        $this->command?->warn('Plans: added Monthly $0.99 and Yearly $7.99 — check the prices in Nova → Plans.');
    }
}
