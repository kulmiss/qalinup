<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Explains in Nova how to type minimum_version for forced updates.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('configs')->where('key', 'app_update')->update([
            'description' => 'Forced update. "minimum_version": a build number like 366 '
                . '(Settings → About shows "Build 366"), or a version like 3.67.0. '
                . 'Apps below it must update before they can be used.',
            'updated_at' => now(),
        ]);
    }

    public function down(): void
    {
        //
    }
};
