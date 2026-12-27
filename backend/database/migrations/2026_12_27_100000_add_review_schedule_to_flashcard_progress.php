<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Smart review (spaced repetition): when each card should come back.
 * See App\Services\ReviewScheduler for the rules.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('flashcard_progress', function (Blueprint $table) {
            $table->unsignedSmallInteger('interval_days')->default(0);
            $table->decimal('ease', 3, 2)->default(2.50);
            $table->unsignedSmallInteger('reps')->default(0);
            $table->timestamp('due_at')->nullable();
            $table->timestamp('last_reviewed_at')->nullable();

            $table->index(['user_id', 'due_at']);
        });

        // Cards studied before today: "learning" ones are due now,
        // "mastered" ones come back a day after they were last answered.
        $nextDay = DB::getDriverName() === 'sqlite'
            ? "datetime(updated_at, '+1 day')"
            : 'DATE_ADD(updated_at, INTERVAL 1 DAY)';

        DB::table('flashcard_progress')->where('status', 'learning')
            ->update(['due_at' => DB::raw('updated_at')]);
        DB::table('flashcard_progress')->where('status', 'mastered')
            ->update(['interval_days' => 1, 'reps' => 1, 'due_at' => DB::raw($nextDay)]);
    }

    public function down(): void
    {
        Schema::table('flashcard_progress', function (Blueprint $table) {
            // Index first: SQLite can't drop a column that still has one.
            $table->dropIndex(['user_id', 'due_at']);
            $table->dropColumn(['interval_days', 'ease', 'reps', 'due_at', 'last_reviewed_at']);
        });
    }
};
