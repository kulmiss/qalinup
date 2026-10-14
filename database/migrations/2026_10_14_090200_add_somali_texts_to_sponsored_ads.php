<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Somali title / body / button for home-feed cards (Nova → Sponsored Ads).
 * Empty = Somali users see the English text.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('sponsored_ads', function (Blueprint $table) {
            $table->string('title_so', 120)->nullable()->after('title');
            $table->string('body_so', 300)->nullable()->after('body');
            $table->string('cta_label_so', 30)->nullable()->after('cta_label');
        });

        // The leaderboard announcement card (LeaderboardAnnouncementSeeder).
        DB::table('sponsored_ads')->where('title', '🏆 Leaderboards are here!')->update([
            'title_so'     => '🏆 Liiska horyaallada ayaa yimid!',
            'body_so'      => 'Ku ciyaar Isku aadi ama Tartanka Xawaaraha xirmo kasta oo arag kaalintaada marka laguu eego qof walba. Ma gaari kartaa #1?',
            'cta_label_so' => 'Hadda ciyaar',
        ]);
    }

    public function down(): void
    {
        Schema::table('sponsored_ads', function (Blueprint $table) {
            $table->dropColumn(['title_so', 'body_so', 'cta_label_so']);
        });
    }
};
