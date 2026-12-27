<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Countries for the onboarding "Where are you from?" step.
 * Edit the JSON in Nova: add, remove or reorder rows.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('configs')->updateOrInsert(
            ['key' => 'countries'],
            [
                'value'       => json_encode([
                    ['code' => 'SO', 'name' => 'Somalia', 'local' => 'Soomaaliya', 'flag' => '🇸🇴'],
                    ['code' => 'DJ', 'name' => 'Djibouti', 'local' => 'Jabuuti', 'flag' => '🇩🇯'],
                    ['code' => 'ET', 'name' => 'Ethiopia', 'local' => 'Itoobiya', 'flag' => '🇪🇹'],
                    ['code' => 'KE', 'name' => 'Kenya', 'local' => 'Kiiniya', 'flag' => '🇰🇪'],
                    ['code' => 'UG', 'name' => 'Uganda', 'local' => 'Ugaandha', 'flag' => '🇺🇬'],
                    ['code' => 'TZ', 'name' => 'Tanzania', 'local' => 'Tansaaniya', 'flag' => '🇹🇿'],
                    ['code' => 'RW', 'name' => 'Rwanda', 'local' => 'Ruwaanda', 'flag' => '🇷🇼'],
                    ['code' => 'BI', 'name' => 'Burundi', 'local' => 'Burundi', 'flag' => '🇧🇮'],
                    ['code' => 'SS', 'name' => 'South Sudan', 'local' => 'Koonfur Suudaan', 'flag' => '🇸🇸'],
                    ['code' => 'SD', 'name' => 'Sudan', 'local' => 'Suudaan', 'flag' => '🇸🇩'],
                    ['code' => 'other', 'name' => 'Another country', 'local' => 'Outside East Africa', 'flag' => '🌍'],
                ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE),
                'description' => 'Onboarding countries. JSON list of {"code", "name", "local", "flag"}. Keep codes stable: users store the code.',
                'created_at'  => now(),
                'updated_at'  => now(),
            ],
        );
    }

    public function down(): void
    {
        DB::table('configs')->where('key', 'countries')->delete();
    }
};
