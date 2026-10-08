<?php

namespace Database\Seeders;

use App\Models\StudySet;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * 500 demo players who have each played Match on EVERY public set, so
 * every set has a full leaderboard (top 50 + "you" further down).
 *
 *   php artisan db:seed --class=MatchLeaderboardSeeder
 *
 * Safe to re-run: it first removes the players it made last time (and
 * their scores). Their uids start with "dummy_", so DemoContentSeeder's
 * wipe removes them too.
 */
class MatchLeaderboardSeeder extends Seeder
{
    private const PLAYERS = 500;
    private const UID_PREFIX = 'dummy_match_';

    private const FIRST = [
        'Hodan', 'Mahad', 'Ayaan', 'Liban', 'Sagal', 'Abdirahman', 'Nasra',
        'Guled', 'Ifrah', 'Khadar', 'Hamda', 'Bashir', 'Fadumo', 'Mustafe',
        'Ilhan', 'Zakariye', 'Ubah', 'Abdiwali', 'Amina', 'Hamza', 'Najma',
        'Yahye', 'Hibo', 'Salman', 'Deeqa', 'Ridwan', 'Maryan', 'Anwar',
        'Sahra', 'Faisal', 'Ikran', 'Mohamed', 'Asha', 'Abdullahi', 'Filsan',
        'Yusuf', 'Kowsar', 'Ahmed', 'Sumaya', 'Omar', 'Hanan', 'Ismail',
        'Nimco', 'Hassan', 'Ruqiya', 'Ali', 'Ladan', 'Abdikarim', 'Shukri',
        'Farhan', 'Muna', 'Jamal', 'Idil', 'Dahir', 'Ayan', 'Abdiqani',
    ];

    private const LAST = [
        'Abdi', 'Warsame', 'Hassan', 'Farah', 'Omar', 'Ali', 'Yusuf', 'Jama',
        'Mohamed', 'Nur', 'Ismail', 'Aden', 'Hirsi', 'Egal', 'Dahir', 'Osman',
        'Samatar', 'Gedi', 'Kahin', 'Duale', 'Barre', 'Mire', 'Qalib', 'Awale',
        'Muse', 'Shire', 'Elmi', 'Bile', 'Guled', 'Hersi', 'Ahmed', 'Abdullahi',
    ];

    public function run(): void
    {
        $this->cleanUp();

        $sets = StudySet::where('visible_to', 'everyone')
            ->has('flashcards', '>=', 2)
            ->get(['id']);

        if ($sets->isEmpty()) {
            $this->command?->warn('No public sets with 2+ cards. Run DemoContentSeeder first.');
            return;
        }

        $userIds = $this->createPlayers();
        $this->createScores($userIds, $sets);

        $this->command?->info('Done. Open any public set → Match → finish a game to see the leaderboard.');
    }

    /** Remove the players (and scores) from the last run. */
    private function cleanUp(): void
    {
        $old = User::where('uid', 'like', self::UID_PREFIX . '%')->pluck('id');
        if ($old->isEmpty()) {
            return;
        }

        foreach ($old->chunk(500) as $chunk) {
            DB::table('match_scores')->whereIn('user_id', $chunk)->delete();
            DB::table('personal_access_tokens')
                ->where('tokenable_type', User::class)
                ->whereIn('tokenable_id', $chunk)
                ->delete();
            User::whereIn('id', $chunk)->delete();
        }

        $this->command?->warn("Removed {$old->count()} old match players.");
    }

    /** 500 users with Somali names and avatars. Returns their ids. */
    private function createPlayers(): array
    {
        $password = Hash::make(Str::random(32)); // one hash for all (fast)
        $styles = ['avataaars', 'adventurer', 'big-smile', 'lorelei', 'notionists', 'micah'];
        $rows = [];

        for ($i = 1; $i <= self::PLAYERS; $i++) {
            $name = self::FIRST[array_rand(self::FIRST)] . ' ' . self::LAST[array_rand(self::LAST)];
            $seed = Str::slug($name) . "-{$i}";
            $created = now()->subDays(rand(5, 120));

            $rows[] = [
                'name'        => $name,
                'email'       => "match{$i}@demo.ilays",
                'password'    => $password,
                'uid'         => self::UID_PREFIX . $i,
                'photo'       => "https://api.dicebear.com/9.x/{$styles[$i % count($styles)]}/png?seed={$seed}&size=128",
                'description' => 'Demo player',
                'status'      => true,
                'is_admin'    => false,
                'created_at'  => $created,
                'updated_at'  => $created,
            ];
        }

        foreach (array_chunk($rows, 250) as $chunk) {
            DB::table('users')->insert($chunk);
        }

        $ids = User::where('uid', 'like', self::UID_PREFIX . '%')->pluck('id')->all();
        $this->command?->info('Created ' . count($ids) . ' match players.');
        return $ids;
    }

    /**
     * Every player gets a best Match time on every public set.
     * Times look real: most players 15–35s, a few fast (8–12s), a tail of
     * slow ones (up to ~90s). Each player also has a personal "skill".
     */
    private function createScores(array $userIds, $sets): void
    {
        // Personal speed: < 1 = faster than average.
        $skill = [];
        foreach ($userIds as $id) {
            $skill[$id] = 0.6 + (mt_rand() / mt_getrandmax()) * 0.9; // 0.6–1.5
        }

        $total = 0;
        foreach ($sets as $n => $set) {
            $rows = [];
            foreach ($userIds as $id) {
                $time = $this->randomTimeMs($skill[$id]);
                $at = now()->subDays(rand(0, 30))->subMinutes(rand(0, 1440));
                $rows[] = [
                    'study_set_id' => $set->id,
                    'user_id'      => $id,
                    'time_ms'      => $time,
                    'plays'        => rand(1, 6),
                    'created_at'   => $at,
                    'updated_at'   => $at,
                ];
            }

            foreach (array_chunk($rows, 500) as $chunk) {
                DB::table('match_scores')->insertOrIgnore($chunk);
            }
            $total += count($rows);

            if (($n + 1) % 10 === 0) {
                $this->command?->info('  …' . ($n + 1) . "/{$sets->count()} sets");
            }
        }

        $this->command?->info("Created {$total} match scores on {$sets->count()} sets.");
    }

    /** One believable best time in ms (never under the API's 1.5s minimum). */
    private function randomTimeMs(float $skill): int
    {
        // Roughly bell-shaped around ~22s (average of 3 randoms).
        $base = (rand(9000, 40000) + rand(9000, 40000) + rand(9000, 40000)) / 3;

        // 1 in 15 is a slow game.
        if (rand(1, 15) === 1) {
            $base += rand(20000, 50000);
        }

        return max(6000, (int) round($base * $skill));
    }
}
