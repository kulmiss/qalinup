<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('study_set_topic', function (Blueprint $table) {
            $table->foreignId('study_set_id')->constrained()->cascadeOnDelete();
            $table->foreignId('topic_id')->constrained()->cascadeOnDelete();
            $table->primary(['study_set_id', 'topic_id']);
            $table->index('topic_id'); // fast "all sets in #Biology"
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('study_set_topic');
    }
};