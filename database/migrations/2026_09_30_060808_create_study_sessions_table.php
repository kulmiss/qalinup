<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('study_sessions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('study_set_id')->nullable()->constrained()->nullOnDelete();
            // Who made the set — for "people who studied your sets".
            $table->foreignId('set_owner_id')->nullable()->constrained('users')->nullOnDelete();
            $table->unsignedSmallInteger('cards_count');
            $table->unsignedInteger('duration_seconds')->default(0);
            // The student's own day/hour, so streaks follow their timezone.
            $table->date('local_date');
            $table->unsignedTinyInteger('local_hour');
            $table->unsignedTinyInteger('weekday'); // 1 = Monday … 5 = Friday … 7 = Sunday
            $table->timestamp('created_at')->useCurrent();

            $table->index(['user_id', 'local_date']);
            $table->index(['set_owner_id', 'user_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('study_sessions');
    }
};