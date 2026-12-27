<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // One row per user per set per round length: their best Speed
        // Round score. Each length (30s, 60s, ...) has its own board.
        Schema::create('speed_round_scores', function (Blueprint $table) {
            $table->id();
            $table->foreignId('study_set_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('seconds');          // round length
            $table->unsignedInteger('score');                 // best score
            $table->unsignedSmallInteger('correct')->default(0);
            $table->unsignedSmallInteger('best_streak')->default(0);
            $table->unsignedInteger('plays')->default(1);
            $table->timestamps();                             // updated_at = when the best was set

            $table->unique(['study_set_id', 'user_id', 'seconds']);
            $table->index(['study_set_id', 'seconds', 'score']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('speed_round_scores');
    }
};
