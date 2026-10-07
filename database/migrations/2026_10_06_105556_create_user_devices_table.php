<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // One row per user per phone, updated on every app launch.
        Schema::create('user_devices', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();

            // Random id the app creates once per install.
            $table->string('device_uid', 64);

            // Phone
            $table->string('platform', 16)->nullable();      // android / ios
            $table->string('manufacturer', 64)->nullable();  // samsung
            $table->string('model', 64)->nullable();         // SM-A165F
            $table->string('os_version', 32)->nullable();    // 14
            $table->unsignedSmallInteger('sdk_int')->nullable(); // 34
            $table->boolean('is_physical')->nullable();      // false = emulator
            $table->string('screen', 32)->nullable();        // 393x851

            // App
            $table->string('app_version', 32)->nullable();   // 1.2.0
            $table->string('build_number', 16)->nullable();  // 12

            // Region
            $table->string('locale', 16)->nullable();        // en-US
            $table->string('timezone', 64)->nullable();      // EAT
            $table->smallInteger('utc_offset')->nullable();  // 180 (minutes)
            $table->string('country', 2)->nullable();        // SO (Cloudflare)

            $table->timestamp('first_seen_at')->nullable();
            $table->timestamp('last_seen_at')->nullable();
            $table->timestamps();

            $table->unique(['user_id', 'device_uid']);
            $table->index('app_version');
            $table->index('last_seen_at');
        });

        Schema::table('users', function (Blueprint $table) {
            $table->timestamp('last_active_at')->nullable()->index();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('user_devices');

        Schema::table('users', function (Blueprint $table) {
            $table->dropIndex(['last_active_at']);
            $table->dropColumn('last_active_at');
        });
    }
};