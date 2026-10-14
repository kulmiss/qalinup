<?php

namespace Database\Seeders;

use App\Models\SponsoredAd;
use App\Models\StudySet;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

/**
 * Home-feed card announcing leaderboards (uses the Sponsored Ads system).
 * Tapping it opens a popular public set straight into Match.
 *
 *   php artisan db:seed --class=LeaderboardAnnouncementSeeder
 *
 * Runs for 14 days at top priority; edit or switch it off in Nova
 * (Engagement → Sponsored Ads). Safe to re-run: it updates the same card.
 */
class LeaderboardAnnouncementSeeder extends Seeder
{
    private const TITLE = '🏆 Leaderboards are here!';

    public function run(): void
    {
        // The set most people have played Match on (else the biggest one).
        $setId = DB::table('match_scores')
            ->join('study_sets', 'study_sets.id', '=', 'match_scores.study_set_id')
            ->where('study_sets.visible_to', 'everyone')
            ->whereNull('study_sets.deleted_at')
            ->groupBy('match_scores.study_set_id')
            ->orderByRaw('COUNT(*) DESC')
            ->value('match_scores.study_set_id')
            ?? StudySet::where('visible_to', 'everyone')
                ->withCount('flashcards')
                ->orderByDesc('flashcards_count')
                ->value('id');

        if (!$setId) {
            $this->command?->warn('No public set to link to. Create one first.');
            return;
        }

        $url = rtrim(config('app.url'), '/') . "/s/{$setId}?play=match";

        SponsoredAd::updateOrCreate(
            ['title' => self::TITLE],
            [
                'advertiser' => 'QalinUp',
                'body'       => 'Play Match or Speed Round on any set and see where you rank against everyone. Can you reach #1?',
                'cta_label'  => 'Play now',
                'title_so'     => '🏆 Liiska horyaallada ayaa yimid!',
                'body_so'      => 'Ku ciyaar Isku aadi ama Tartanka Xawaaraha xirmo kasta oo arag kaalintaada marka laguu eego qof walba. Ma gaari kartaa #1?',
                'cta_label_so' => 'Hadda ciyaar',
                'url'        => $url,
                'active'     => true,
                'priority'   => 1000,
                'starts_at'  => now(),
                'ends_at'    => now()->addDays(14),
            ],
        );

        $this->command?->info("Leaderboard card is live for 14 days → {$url}");
    }
}
