<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // One row per user per set: their best Match time.
        Schema::create('match_scores', function (Blueprint $table) {
            $table->id();
            $table->foreignId('study_set_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->unsignedInteger('time_ms');
            $table->unsignedInteger('plays')->default(1);
            $table->timestamps();

            $table->unique(['study_set_id', 'user_id']);
            $table->index(['study_set_id', 'time_ms']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('match_scores');
    }
};