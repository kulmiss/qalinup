<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Daily study reminders: notifications can carry their own text
 * (title, body, data), plus two switches in the configs table.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('user_notifications', function (Blueprint $table) {
            $table->string('title', 120)->nullable()->after('type');
            $table->string('body', 255)->nullable()->after('title');
            $table->json('data')->nullable()->after('body'); // icon, set_id, …
        });

        foreach ([
            ['daily_reminders_enabled', '1', 'Daily study reminder (push + in-app) for people who have not opened the app today: 1 = on, 0 = off.'],
            ['daily_reminder_time', '19:00', 'When the daily reminder goes out, Somalia time (HH:MM, 24h).'],
        ] as [$key, $value, $description]) {
            DB::table('configs')->updateOrInsert(
                ['key' => $key],
                ['value' => $value, 'description' => $description, 'created_at' => now(), 'updated_at' => now()],
            );
        }
    }

    public function down(): void
    {
        Schema::table('user_notifications', function (Blueprint $table) {
            $table->dropColumn(['title', 'body', 'data']);
        });
        DB::table('configs')->whereIn('key', ['daily_reminders_enabled', 'daily_reminder_time'])->delete();
    }
};
