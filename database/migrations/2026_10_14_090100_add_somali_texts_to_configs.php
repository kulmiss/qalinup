<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * Somali versions of the maintenance and force-update texts.
 * Adds "title_so" / "message_so" (maintenance) and "update_title_so" /
 * "update_message_so" (app_update) only where they're missing.
 * Edit them in Nova → Configs next to the English ones.
 */
return new class extends Migration
{
    private const TEXTS = [
        'maintenance' => [
            'title_so'   => 'Dayactir ayaa socda',
            'message_so' => 'App-ka ayaan hagaajinaynaa. Fadlan dhawaan isku day mar kale.',
        ],
        'app_update' => [
            'update_title_so'   => 'Cusbooneysiin ayaa loo baahan yahay',
            'update_message_so' => 'Nooc cusub ayaa diyaar ah. Fadlan cusbooneysii si aad u sii wadato.',
        ],
    ];

    public function up(): void
    {
        foreach (self::TEXTS as $key => $texts) {
            $value = DB::table('configs')->where('key', $key)->value('value');
            $payload = json_decode((string) $value, true);
            if (!is_array($payload)) {
                continue;
            }

            $payload += $texts; // keeps anything already there

            DB::table('configs')->where('key', $key)->update([
                'value'      => json_encode($payload, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE),
                'updated_at' => now(),
            ]);

            Cache::forget('config:' . $key);
            Cache::forget('config:global:' . $key);
        }
        Cache::forget('configs:all');
    }

    public function down(): void
    {
        // Leaving the Somali texts in place is harmless.
    }
};
