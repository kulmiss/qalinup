<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * User emails: when each was last sent (so nobody gets spammed), and
 * the unsubscribe from reminder emails. Plus the Nova switches.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->timestamp('welcome_emailed_at')->nullable();
            $table->timestamp('welcome_back_emailed_at')->nullable();
            $table->timestamp('inactive_emailed_at')->nullable();
            $table->timestamp('email_opt_out_at')->nullable();
        });

        foreach ([
            ['emails_enabled', '1', 'Emails to users (welcome, welcome back, Plus, inactive): 1 = on, 0 = off.'],
            ['inactive_email_days', '7', 'Days without opening the app before the "we miss you" email. Sent again at most once a month.'],
        ] as [$key, $value, $description]) {
            if (!DB::table('configs')->where('key', $key)->exists()) {
                DB::table('configs')->insert([
                    'key'         => $key,
                    'value'       => $value,
                    'description' => $description,
                    'created_at'  => now(),
                    'updated_at'  => now(),
                ]);
            }
        }
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['welcome_emailed_at', 'welcome_back_emailed_at', 'inactive_emailed_at', 'email_opt_out_at']);
        });

        DB::table('configs')->whereIn('key', ['emails_enabled', 'inactive_email_days'])->delete();
    }
};
