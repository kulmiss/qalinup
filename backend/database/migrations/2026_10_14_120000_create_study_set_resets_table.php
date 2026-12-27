<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * When a user last pressed "Reset progress" on a set.
 * - Study mode ✓ only count games played after it.
 * - The set stays in "Jump back in" after a reset.
 * (Free-play locks still count every game ever played.)
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('study_set_resets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('study_set_id')->constrained()->cascadeOnDelete();
            $table->timestamp('reset_at');
            $table->unique(['user_id', 'study_set_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('study_set_resets');
    }
};
