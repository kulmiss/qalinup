<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Support contacts in one row (configs table), read by the app's
 * Support & About screen. Edit the JSON in Nova.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('configs')->updateOrInsert(
            ['key' => 'support'],
            [
                'value'       => json_encode([
                    'email'    => 'info@kulmiss.com',
                    'whatsapp' => '+251912618550',
                    'website'  => 'https://ilays.kulmiss.com',
                ], JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES),
                'description' => 'Support contacts shown in the app. JSON: "email", "whatsapp" (with country code) and "website". Empty whatsapp hides the chat option.',
                'created_at'  => now(),
                'updated_at'  => now(),
            ],
        );
    }

    public function down(): void
    {
        DB::table('configs')->where('key', 'support')->delete();
    }
};
