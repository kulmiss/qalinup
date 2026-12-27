<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Classes: a teacher (owner), students who joined with a code, and sets. */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('classes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('owner_id')->constrained('users')->cascadeOnDelete();
            $table->string('name', 60);
            $table->string('join_code', 8)->unique();
            $table->timestamps();
            $table->softDeletes();
        });

        Schema::create('class_members', function (Blueprint $table) {
            $table->id();
            $table->foreignId('class_id')->constrained('classes')->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->timestamp('joined_at')->useCurrent();

            $table->unique(['class_id', 'user_id']);
            $table->index(['user_id', 'class_id']); // "is this user in the class?"
        });

        Schema::create('class_sets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('class_id')->constrained('classes')->cascadeOnDelete();
            $table->foreignId('study_set_id')->constrained()->cascadeOnDelete();
            $table->foreignId('added_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('created_at')->useCurrent();

            $table->unique(['class_id', 'study_set_id']);
            $table->index(['study_set_id', 'class_id']); // "is this set in a class?"
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('class_sets');
        Schema::dropIfExists('class_members');
        Schema::dropIfExists('classes');
    }
};
