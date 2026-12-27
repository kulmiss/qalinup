<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * "Make cards from a photo or PDF": one row per question sent to the AI
 * (for the monthly limit and the costs), and its switches in Nova → Settings.
 * The uploaded file itself is never kept.
 */
return new class extends Migration
{
    private const CONFIGS = [
        'ai_cards_enabled'        => ['1', 'Make cards from a photo or PDF with AI: 1 = on, 0 = off. Also needs ANTHROPIC_API_KEY in .env.'],
        'ai_cards_free_per_month' => ['3', 'AI cards: how many photos/PDFs a free user can turn into cards each month.'],
        'ai_cards_plus_per_month' => ['50', 'AI cards: how many photos/PDFs a Plus user can turn into cards each month.'],
    ];

    public function up(): void
    {
        Schema::create('ai_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('kind', 20);              // image | pdf
            $table->unsignedSmallInteger('pages')->default(1);
            $table->string('status', 20);            // success | empty | failed
            $table->unsignedInteger('input_tokens')->nullable();
            $table->unsignedInteger('output_tokens')->nullable();
            $table->timestamp('created_at')->nullable();

            $table->index(['user_id', 'status', 'created_at']);
        });

        foreach (self::CONFIGS as $key => [$value, $description]) {
            // Never overwrite a value that's already there.
            DB::table('configs')->insertOrIgnore([
                'key'         => $key,
                'value'       => $value,
                'description' => $description,
                'created_at'  => now(),
                'updated_at'  => now(),
            ]);
        }
    }

    public function down(): void
    {
        DB::table('configs')->whereIn('key', array_keys(self::CONFIGS))->delete();
        Schema::dropIfExists('ai_requests');
    }
};
