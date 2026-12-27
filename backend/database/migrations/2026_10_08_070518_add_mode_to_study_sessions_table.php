<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Which study mode a session was: flashcards, test, match,
     * true_false, memory, speed_round. Lets the set page tick
     * the modes you've already played.
     */
    public function up(): void
    {
        Schema::table('study_sessions', function (Blueprint $table) {
            $table->string('mode', 20)->nullable()->after('study_set_id');
            $table->index(['user_id', 'study_set_id', 'mode']);
        });
    }

    public function down(): void
    {
        Schema::table('study_sessions', function (Blueprint $table) {
            $table->dropIndex(['user_id', 'study_set_id', 'mode']);
            $table->dropColumn('mode');
        });
    }
};