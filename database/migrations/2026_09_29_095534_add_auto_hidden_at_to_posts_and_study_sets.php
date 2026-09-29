<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('posts', function (Blueprint $table) {
            $table->timestamp('auto_hidden_at')->nullable()->after('visible_to');
        });

        Schema::table('study_sets', function (Blueprint $table) {
            $table->timestamp('auto_hidden_at')->nullable()->after('visible_to');
        });

        // The threshold lives in configs. Adjust the column names if your
        // configs table differs (e.g. has app_id or description columns).
        DB::table('configs')->updateOrInsert(
            ['key' => 'report_auto_hide_threshold'],
            ['value' => '3', 'created_at' => now(), 'updated_at' => now()],
        );
    }

    public function down(): void
    {
        Schema::table('posts', fn (Blueprint $t) => $t->dropColumn('auto_hidden_at'));
        Schema::table('study_sets', fn (Blueprint $t) => $t->dropColumn('auto_hidden_at'));
        DB::table('configs')->where('key', 'report_auto_hide_threshold')->delete();
    }
};