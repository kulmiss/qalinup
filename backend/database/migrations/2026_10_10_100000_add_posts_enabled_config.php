<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** Switch to show/hide posts in the app (1 = show, 0 = hide). */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('configs')->updateOrInsert(
            ['key' => 'posts_enabled'],
            [
                'value'       => '1',
                'description' => 'Show posts in the app: 1 = on, 0 = off (hides the feed posts, Post button, Posts tabs and search results).',
                'created_at'  => now(),
                'updated_at'  => now(),
            ],
        );
    }

    public function down(): void
    {
        DB::table('configs')->where('key', 'posts_enabled')->delete();
    }
};
