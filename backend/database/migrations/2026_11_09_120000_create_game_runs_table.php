<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * One row per Match / Speed Round game, started by the app when the clock
 * starts. A leaderboard score is only accepted with its run, and the
 * server's own clock must agree with the score (see App\Models\GameRun).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('game_runs', function (Blueprint $t) {
            $t->id();
            $t->string('token', 40)->unique();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('study_set_id')->constrained()->cascadeOnDelete();
            $t->string('mode', 16);                       // match | speed
            $t->unsignedSmallInteger('seconds')->nullable(); // Speed Round length
            $t->unsignedBigInteger('started_ms');         // server clock, milliseconds
            $t->unsignedInteger('result')->nullable();    // time_ms or points sent with it
            $t->timestamp('used_at')->nullable();
            $t->timestamps();

            $t->index(['user_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('game_runs');
    }
};
