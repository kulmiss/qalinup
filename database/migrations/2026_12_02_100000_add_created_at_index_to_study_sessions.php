<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Home "Popular sets" counts learners of the last 30 days. Without this
 * index MySQL read every study session ever (a table that grows forever);
 * now it reads only the last 30 days, straight from the index.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('study_sessions', function (Blueprint $table) {
            $table->index(['created_at', 'study_set_id', 'user_id'], 'study_sessions_recent_learners_index');
        });
    }

    public function down(): void
    {
        Schema::table('study_sessions', function (Blueprint $table) {
            $table->dropIndex('study_sessions_recent_learners_index');
        });
    }
};
