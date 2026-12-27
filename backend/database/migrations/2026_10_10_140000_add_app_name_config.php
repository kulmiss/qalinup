<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * The app's name in one place (configs table). Web pages, share
 * previews, payment and achievement texts, and the app itself read it.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('configs')->updateOrInsert(
            ['key' => 'app_name'],
            [
                'value'       => (string) config('app.name'),
                'description' => "The app's name, shown on web pages, share previews, notifications and in the app. Change it here to rename everywhere.",
                'created_at'  => now(),
                'updated_at'  => now(),
            ],
        );
    }

    public function down(): void
    {
        DB::table('configs')->where('key', 'app_name')->delete();
    }
};
