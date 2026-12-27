<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('level', 32)->nullable();
            $table->string('goal', 32)->nullable();
            $table->timestamp('onboarded_at')->nullable();
        });

        Schema::create('user_topic', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('topic_id')->constrained()->cascadeOnDelete();
            $table->timestamps();
            $table->unique(['user_id', 'topic_id']);
        });

        // Existing users skip the walkthrough; only new sign-ups see it.
        DB::table('users')
            ->whereNull('onboarded_at')
            ->update(['onboarded_at' => DB::raw('created_at')]);
    }

    public function down(): void
    {
        Schema::dropIfExists('user_topic');

        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['level', 'goal', 'onboarded_at']);
        });
    }
};