<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('questions', function (Blueprint $title) {
            $title->id();
            
            // Links each flashcard/question to its parent collection
            $title->foreignId('collection_id')->constrained()->cascadeOnDelete();
            
            $title->text('question_text'); // Front of card (Term/Question)
            $title->text('answer_text');   // Back of card (Definition/Answer)
            
            $title->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('questions');
    }
};