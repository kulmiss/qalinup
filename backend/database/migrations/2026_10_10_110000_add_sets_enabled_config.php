<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** Switch to show/hide flashcard sets in the app (1 = show, 0 = hide). */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('configs')->updateOrInsert(
            ['key' => 'sets_enabled'],
            [
                'value'       => '1',
                'description' => 'Show flashcard sets in the app: 1 = on, 0 = off (hides sets in the feed, home games and rows, library, profiles, search and the create button).',
                'created_at'  => now(),
                'updated_at'  => now(),
            ],
        );
    }

    public function down(): void
    {
        DB::table('configs')->where('key', 'sets_enabled')->delete();
    }
};
