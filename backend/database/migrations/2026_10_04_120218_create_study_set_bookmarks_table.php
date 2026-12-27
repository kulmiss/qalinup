<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('study_set_bookmarks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('study_set_id')->constrained()->cascadeOnDelete();
            $table->timestamps();

            // One save per user per set.
            $table->unique(['user_id', 'study_set_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('study_set_bookmarks');
    }
};