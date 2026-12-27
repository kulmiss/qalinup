<?php
// database/migrations/xxxx_xx_xx_xxxxxx_create_flashcards_table.php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('flashcards', function (Blueprint $table) {
            $table->id();
            $table->foreignId('study_set_id')->constrained()->cascadeOnDelete();

            $table->string('term');
            $table->text('definition');

            // Important: so the order the user created the cards is preserved
            $table->unsignedInteger('position')->default(0);

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('flashcards');
    }
};
