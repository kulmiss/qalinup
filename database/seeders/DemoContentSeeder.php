<?php

namespace Database\Seeders;

use App\Models\Flashcard;
use App\Models\Post;
use App\Models\PostImage;
use App\Models\PostLike;
use App\Models\Report;
use App\Models\SponsoredAd;
use App\Models\StudySession;
use App\Models\UserAchievement;
use App\Models\UserNotification;
use App\Services\AchievementService;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Schema;
use App\Models\StudySet;
use App\Models\Topic;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * ⚠️  Wipes ALL content (every user's posts, sets, likes, reports,
 * notifications, study sessions and badges) and fills the app with
 * fresh demo data:
 *
 *   • 30 demo users with avatars
 *   • ~60 flashcard sets with topics + 5 public sets on your account
 *   • ~46 posts (galleries of 1–4 photos, topics) + 3 posts of yours
 *   • ~300 likes, each with its "liked your post" notification
 *   • ~500 study sessions (streaks, late nights, Fridays)
 *   • badges earned from all of the above (+ 3 in your notifications)
 *   • a few pending reports for Nova → Reports
 *   • onboarding (level, goal, topics) for every demo user
 *   • card progress on your sets + 2 public ones ("Jump back in")
 *   • saved sets and starred cards (yours and demo users')
 *   • 3 sponsored cards for the home feed
 *
 * Kept: real user accounts (you stay logged in), configs, topics,
 * achievement definitions, device tokens.
 *
 *   php artisan db:seed --class=DemoContentSeeder
 */
class DemoContentSeeder extends Seeder
{
    private const UID_PREFIX = 'dummy_';

    /** Each topic is created this many times, by different authors. */
    private const COPIES_PER_TOPIC = 2;

    /** Roughly this share of posts get a photo. */
    private const IMAGE_EVERY = 2; // every 2nd post

    private const USERS = [
        'Hodan Abdi',
        'Mahad Warsame',
        'Ayaan Hassan',
        'Liban Farah',
        'Sagal Omar',
        'Abdirahman Ali',
        'Nasra Yusuf',
        'Guled Jama',
        'Ifrah Mohamed',
        'Khadar Nur',
        'Hamda Ismail',
        'Bashir Aden',
        'Fadumo Hirsi',
        'Mustafe Egal',
        'Ilhan Dahir',
        'Zakariye Osman',
        'Ubah Samatar',
        'Abdiwali Gedi',
        'Amina Kahin',
        'Hamza Duale',
        'Najma Barre',
        'Yahye Mire',
        'Hibo Qalib',
        'Salman Awale',
        'Deeqa Muse',
        'Ridwan Shire',
        'Maryan Elmi',
        'Anwar Bile',
        'Sahra Guled',
        'Faisal Hersi',
    ];

    /** Title variations so the two copies of a topic don't look identical. */
    private const TITLE_STYLES = [
        '%s',
        '%s — Revision',
        '%s (Form 3)',
        '%s (Form 4)',
        '%s: Exam Prep',
        '%s — Quick Review',
    ];

    public function run(): void
    {
        $this->wipeEverything();

        // You = the account that used the app most recently.
        $real = $this->realUser();
        if (!$real) {
            $this->command?->warn('No app login found — log in once from the app, then re-run.');
        }

        $users = DB::transaction(function () use ($real) {
            $users = $this->seedUsers();
            $this->seedOnboarding($users);
            $this->seedSets($users, $real);
            return $users;
        });

        // Posts outside the transaction: they download images.
        $this->seedPosts($users);

        $this->seedLikes($users);

        $this->seedReports($users);

        if ($real) {
            $this->seedRealUserPosts($real, $users);
        }

        $this->seedProgress($users, $real);
        $this->seedBookmarks($users, $real);
        $this->seedSponsoredAds();

        $this->seedStudySessions($users, $real);
        $this->seedAchievements($users, $real);

        $this->command?->info('Demo content ready. Pull to refresh in the app.');
    }

    // ------------------------------------------------------------------
    // Wipe ALL content (every user's), keep accounts & settings
    // ------------------------------------------------------------------
    /**
     * Removes every post, set, card, like, report, notification, study
     * session, earned badge and uploaded post photo — for all users —
     * then deletes the demo accounts.
     *
     * Kept: real user accounts (so you stay logged in), configs, topics,
     * achievement definitions, device tokens.
     */
    private function wipeEverything(): void
    {
        $tables = [
            'post_topic',
            'study_set_topic',
            'post_images',
            'post_likes',
            'reports',
            'user_notifications',
            'study_sessions',
            'flashcard_progress',
            'user_achievements',
            'flashcards',
            'posts',
            'study_sets',
            'flashcard_bookmarks',
            'study_set_bookmarks',
            'sponsored_ads',
        ];

        Schema::disableForeignKeyConstraints();
        foreach ($tables as $table) {
            if (Schema::hasTable($table)) {
                DB::table($table)->truncate();
            }
        }
        Schema::enableForeignKeyConstraints();

        // Every uploaded post photo.
        Storage::disk('public')->deleteDirectory('posts');
        Storage::disk('public')->makeDirectory('posts');

        // Demo accounts (their tokens/devices go with them via FKs).
        $demo = User::where('uid', 'like', self::UID_PREFIX . '%')->pluck('id');
        DB::table('device_tokens')->whereIn('user_id', $demo)->delete();
        User::whereIn('id', $demo)->delete();

        $this->command?->warn('Wiped all posts, sets, likes, reports, notifications, study sessions, bookmarks, ads and badges.');
    }

    /**
     * The account that used the app most recently (latest Sanctum token).
     * Called after the wipe, so demo accounts are already gone.
     */
    private function realUser(): ?User
    {
        $id = DB::table('personal_access_tokens')
            ->where('tokenable_type', User::class)
            ->orderByDesc('last_used_at')
            ->orderByDesc('id')
            ->value('tokenable_id');

        return $id ? User::find($id) : null;
    }

    // ------------------------------------------------------------------
    // Users
    // ------------------------------------------------------------------
    private function seedUsers()
    {
        $users = collect();
        $styles = ['avataaars', 'adventurer', 'big-smile', 'lorelei', 'notionists'];

        foreach (self::USERS as $i => $name) {
            $seed = Str::slug($name);
            $style = $styles[$i % count($styles)];

            $users->push(User::forceCreate([
                'name'        => $name,
                'email'       => "{$seed}@demo.ilays",
                'password'    => Hash::make(Str::random(32)),
                'uid'         => self::UID_PREFIX . ($i + 1),
                // PNG, not SVG: CachedNetworkImage can't draw SVG.
                'photo'       => "https://api.dicebear.com/9.x/{$style}/png?seed={$seed}&size=128",
                'description' => 'Demo account',
                'status'      => true,
                'is_admin'    => false,
                'created_at'  => now()->subDays(rand(40, 120)),
                'updated_at'  => now()->subDays(rand(0, 39)),
            ]));
        }

        $this->command?->info("Created {$users->count()} demo users.");
        return $users;
    }

    // ------------------------------------------------------------------
    // Flashcard sets
    // ------------------------------------------------------------------
    private function seedSets($users, ?User $realUser): void
    {
        $topics = $this->setContent();
        $count = 0;
        $n = 0;

        for ($copy = 0; $copy < self::COPIES_PER_TOPIC; $copy++) {
            foreach ($topics as $t => [$title, $description, $cards]) {
                $owner = $users[($t * 7 + $copy * 13) % $users->count()];
                $style = self::TITLE_STYLES[($t + $copy * 3) % count(self::TITLE_STYLES)];

                // Second copy: a shuffled subset, like a classmate's own version.
                $copyCards = $copy === 0
                    ? $cards
                    : collect($cards)->shuffle()->take(max(4, count($cards) - 2))->values()->all();

                $this->createSet(
                    $owner->id,
                    sprintf($style, $title),
                    $description,
                    $copyCards,
                    $this->visibility($n++),
                );
                $count++;
            }
        }

        // You get a few sets so "Jump back in" has content.
        if ($realUser) {
            foreach (array_slice($topics, 0, 5) as [$title, $description, $cards]) {
                $this->createSet($realUser->id, $title, $description, $cards, 'everyone');
                $count++;
            }
            $this->command?->info("Added 5 demo sets to your account ({$realUser->name}).");
        }

        // 1–2 topics per demo set, so topic feeds show sets too.
        $topicIds = $this->seedTopics();
        StudySet::query()->get()
            ->each(fn(StudySet $set) => $set->topics()->syncWithoutDetaching(
                $topicIds->random(min(rand(1, 2), $topicIds->count()))->all()
            ));

        $this->command?->info("Created {$count} flashcard sets.");
    }

    private function createSet(int $userId, string $title, string $description, array $cards, string $visibleTo): void
    {
        $created = now()->subDays(rand(0, 60))->subMinutes(rand(0, 1440));

        $set = StudySet::forceCreate([
            'user_id'     => $userId,
            'title'       => $title,
            'description' => $description,
            'visible_to'  => $visibleTo,
            'editable_by' => 'just_me',
            'created_at'  => $created,
            'updated_at'  => (clone $created)->addHours(rand(0, 96))->min(now()),
        ]);

        foreach (array_values($cards) as $pos => [$term, $definition]) {
            Flashcard::create([
                'study_set_id' => $set->id,
                'term'         => $term,
                'definition'   => $definition,
                'position'     => $pos,
            ]);
        }
    }

    /** Mostly public, with some link-only / private to test visibility. */
    private function visibility(int $i): string
    {
        return match (true) {
            $i % 9 === 4  => 'people_with_link',
            $i % 11 === 7 => 'just_me',
            default       => 'everyone',
        };
    }

    // ------------------------------------------------------------------
    // Posts
    // ------------------------------------------------------------------
    private function seedPosts($users): void
    {
        $posts = $this->postContent();
        $withImages = 0;
        $topicIds = $this->seedTopics();
        $total = count($posts);

        foreach ($posts as $i => $body) {
            $owner = $users[($i * 7 + 3) % $users->count()];
            $created = now()->subDays(rand(0, 45))->subMinutes(rand(0, 1440));

            // Every 2nd post gets 1–3 photos (some become galleries).
            $paths = $i % self::IMAGE_EVERY === 0
                ? $this->downloadImages($i, rand(1, 3))
                : [];
            if ($paths) {
                $withImages++;
            }

            $post = Post::forceCreate([
                'user_id'    => $owner->id,
                'body'       => $body,
                'image_path' => $paths[0] ?? null,
                'visible_to' => match (true) {
                    $i % 13 === 6  => 'just_me',
                    $i % 17 === 9  => 'people_with_link',
                    default        => 'everyone',
                },
                'created_at' => $created,
                'updated_at' => $created,
            ]);
            $this->attachImages($post, $paths);
            $this->attachTopics($post, $topicIds);

            if (($i + 1) % 10 === 0) {
                $this->command?->info('  …' . ($i + 1) . "/{$total} posts");
            }
        }

        // A few image-only posts (no text), like real photo shares.
        foreach (range(1, 6) as $k) {
            $paths = $this->downloadImages(1000 + $k * 10, rand(1, 4));
            if (!$paths) {
                continue;
            }
            $withImages++;
            $total++;
            $created = now()->subDays(rand(0, 30))->subMinutes(rand(0, 1440));

            $post = Post::forceCreate([
                'user_id'    => $users[($k * 11) % $users->count()]->id,
                'body'       => null,
                'image_path' => $paths[0],
                'visible_to' => 'everyone',
                'created_at' => $created,
                'updated_at' => $created,
            ]);
            $this->attachImages($post, $paths);
        }

        $this->command?->info("Created {$total} posts ({$withImages} with images).");
    }

    // ------------------------------------------------------------------
    // Likes
    // ------------------------------------------------------------------
    /**
     * Demo users like each other's public posts. Popularity varies a lot
     * (a few posts get many likes, most get a handful) so it looks real.
     */
    private function seedLikes($users): void
    {
        $posts = Post::whereIn('user_id', $users->pluck('id'))
            ->where('visible_to', '!=', 'just_me')
            ->get(['id', 'user_id', 'created_at']);

        $rows = [];
        foreach ($posts as $post) {
            // Skewed: roughly 1 in 5 posts is a "hit".
            $max = rand(1, 5) === 1 ? 25 : 8;
            $likers = $users
                ->where('id', '!=', $post->user_id) // no liking your own post
                ->shuffle()
                ->take(rand(0, $max));

            foreach ($likers as $u) {
                $at = $post->created_at->copy()->addMinutes(rand(5, 60 * 48))->min(now());
                $rows[] = [
                    'post_id'    => $post->id,
                    'user_id'    => $u->id,
                    'created_at' => $at,
                    'updated_at' => $at,
                ];
            }
        }

        foreach (array_chunk($rows, 500) as $chunk) {
            PostLike::insert($chunk);
        }

        $this->notifyLikes($rows);

        $this->command?->info('Created ' . count($rows) . ' likes.');
    }

    /** "X liked your post" rows for likes; older ones already read. */
    private function notifyLikes(array $likeRows): void
    {
        if (!$likeRows) {
            return;
        }

        $owners = Post::whereIn('id', array_unique(array_column($likeRows, 'post_id')))
            ->pluck('user_id', 'id');

        $rows = [];
        foreach ($likeRows as $like) {
            $at = Carbon::parse($like['created_at']);
            $rows[] = [
                'user_id'    => $owners[$like['post_id']],
                'actor_id'   => $like['user_id'],
                'type'       => 'post_like',
                'post_id'    => $like['post_id'],
                // Anything older than 2 days has been "seen".
                'read_at'    => $at->lt(now()->subDays(2)) ? $at->copy()->addHour() : null,
                'created_at' => $at,
                'updated_at' => $at,
            ];
        }

        foreach (array_chunk($rows, 500) as $chunk) {
            UserNotification::insertOrIgnore($chunk);
        }
    }

    // ------------------------------------------------------------------
    // Your own posts, liked by classmates (fills your notifications)
    // ------------------------------------------------------------------
    private function seedRealUserPosts(User $real, $users): void
    {
        $bodies = [
            'Just made my first Ilays set — Biology cells. Tell me what you think! 🧬',
            'Anyone else revising for the national exam this month? Let’s study together 📚',
            'Tip: study 20 minutes, rest 5. My flashcards finally stick!',
        ];
        $topicIds = $this->seedTopics();
        $likes = [];

        foreach ($bodies as $i => $body) {
            $created = now()->subDays(3 - $i)->subHours(rand(1, 8));
            $post = Post::forceCreate([
                'user_id'    => $real->id,
                'body'       => $body,
                'visible_to' => 'everyone',
                'created_at' => $created,
                'updated_at' => $created,
            ]);
            $this->attachTopics($post, $topicIds);

            foreach ($users->shuffle()->take(rand(4, 12)) as $u) {
                $at = $created->copy()->addMinutes(rand(10, 60 * 30))->min(now());
                $likes[] = [
                    'post_id'    => $post->id,
                    'user_id'    => $u->id,
                    'created_at' => $at,
                    'updated_at' => $at,
                ];
            }
        }

        PostLike::insert($likes);
        $this->notifyLikes($likes);

        $this->command?->info('Added 3 posts to your account with ' . count($likes) . ' likes.');
    }

    // ------------------------------------------------------------------
    // Onboarding: level, goal and 2–4 picked topics per demo user
    // ------------------------------------------------------------------
    private function seedOnboarding($users): void
    {
        $levels = ['form1', 'form2', 'form3', 'form4', 'form4', 'form4', 'university', 'other'];
        $goals = ['exam', 'exam', 'learn', 'revise', 'teach'];
        $topicIds = $this->seedTopics();

        foreach ($users as $u) {
            $u->forceFill([
                'level'        => $levels[array_rand($levels)],
                'goal'         => $goals[array_rand($goals)],
                'onboarded_at' => $u->created_at->copy()->addMinutes(rand(1, 10)),
            ])->save();

            $u->interests()->sync($topicIds->random(rand(2, 4))->all());
        }

        $this->command?->info('Onboarded ' . $users->count() . ' demo users.');
    }

    // ------------------------------------------------------------------
    // Card progress ("Jump back in", mastered / learning counts)
    // ------------------------------------------------------------------

    /** Sets you have progress on; your study sessions use these. */
    private array $realStudiedSetIds = [];

    private function seedProgress($users, ?User $real): void
    {
        $rows = [];

        if ($real) {
            // 3 of your own sets + 2 public sets from others.
            $sets = StudySet::where('user_id', $real->id)->orderBy('id')->take(3)->get()
                ->concat(
                    StudySet::where('user_id', '!=', $real->id)
                        ->where('visible_to', 'everyone')
                        ->has('flashcards', '>=', 5)
                        ->inRandomOrder()->take(2)->get()
                );

            // Different stages so the cards look different:
            // almost done, halfway, just started…
            $stages = [[0.8, 0.1], [0.4, 0.3], [0.1, 0.2], [0.5, 0.2], [0.2, 0.4]];

            foreach ($sets->values() as $i => $set) {
                [$m, $l] = $stages[$i % count($stages)];
                // Most recent first: set 0 was studied today.
                $at = now()->subDays($i)->subHours(rand(0, 5));
                array_push($rows, ...$this->progressRows($real->id, $set->id, $m, $l, $at));
                $this->realStudiedSetIds[] = $set->id;
            }
        }

        // Demo users: 1–3 public sets each, so data looks lived-in.
        $public = StudySet::where('visible_to', 'everyone')->pluck('id');
        foreach ($users as $u) {
            foreach ($public->random(min(rand(1, 3), $public->count())) as $setId) {
                $at = now()->subDays(rand(0, 20))->subHours(rand(0, 23));
                array_push($rows, ...$this->progressRows($u->id, $setId, rand(1, 7) / 10, rand(1, 3) / 10, $at));
            }
        }

        foreach (array_chunk($rows, 500) as $chunk) {
            DB::table('flashcard_progress')->insertOrIgnore($chunk);
        }

        $this->command?->info('Created ' . count($rows) . ' card progress rows.');
    }

    /** Rows for one user on one set: a share mastered, a share learning, rest new. */
    private function progressRows(int $userId, int $setId, float $masteredShare, float $learningShare, Carbon $at): array
    {
        $cards = Flashcard::where('study_set_id', $setId)->pluck('id')->shuffle()->values();
        $n = $cards->count();
        $mastered = max(1, (int) round($n * $masteredShare));
        $learning = max(1, (int) round($n * $learningShare));

        $rows = [];
        foreach ($cards->take($mastered + $learning) as $i => $cardId) {
            $isMastered = $i < $mastered;
            $time = $at->copy()->subMinutes(rand(0, 30));
            $rows[] = [
                'user_id'      => $userId,
                'flashcard_id' => $cardId,
                'status'       => $isMastered ? 'mastered' : 'learning',
                'times_known'  => $isMastered ? rand(2, 5) : rand(0, 1),
                'times_missed' => $isMastered ? rand(0, 1) : rand(1, 3),
                'created_at'   => $time->copy()->subDays(rand(0, 3)),
                'updated_at'   => $time,
            ];
        }
        return $rows;
    }

    // ------------------------------------------------------------------
    // Saved sets + starred cards
    // ------------------------------------------------------------------
    private function seedBookmarks($users, ?User $real): void
    {
        $public = StudySet::where('visible_to', 'everyone')->get(['id', 'user_id']);
        $setRows = [];
        $cardRows = [];

        $save = function (int $userId, int $howMany) use ($public, &$setRows) {
            $others = $public->where('user_id', '!=', $userId);
            foreach ($others->random(min($howMany, $others->count())) as $set) {
                $at = now()->subDays(rand(0, 30))->subHours(rand(0, 23));
                $setRows[] = [
                    'user_id'      => $userId,
                    'study_set_id' => $set->id,
                    'created_at'   => $at,
                    'updated_at'   => $at,
                ];
            }
        };

        foreach ($users as $u) {
            $save($u->id, rand(0, 4));
        }

        if ($real) {
            $save($real->id, 4);

            // Star a few cards in the sets you're studying.
            $cards = Flashcard::whereIn('study_set_id', $this->realStudiedSetIds)
                ->inRandomOrder()->take(6)->pluck('id');
            foreach ($cards as $cardId) {
                $at = now()->subDays(rand(0, 6))->subHours(rand(0, 23));
                $cardRows[] = [
                    'user_id'      => $real->id,
                    'flashcard_id' => $cardId,
                    'created_at'   => $at,
                    'updated_at'   => $at,
                ];
            }
        }

        foreach (array_chunk($setRows, 500) as $chunk) {
            DB::table('study_set_bookmarks')->insertOrIgnore($chunk);
        }
        DB::table('flashcard_bookmarks')->insertOrIgnore($cardRows);

        $this->command?->info('Saved ' . count($setRows) . ' sets and starred ' . count($cardRows) . ' cards.');
    }

    // ------------------------------------------------------------------
    // Sponsored cards (house ads for Kulmiss apps)
    // ------------------------------------------------------------------
    private function seedSponsoredAds(): void
    {
        $ads = [
            ['Class Project', 'Prepare for the national exam', 'Thousands of past-paper questions for Form 4. Practise anywhere, even offline.', 'Get the app', 3],
            ['Class Lite', 'Light on data, big on practice', 'The same exam questions in a smaller app for older phones.', 'Try it free', 2],
            ['Kulmiss', 'Somali learning apps', 'Faith, general knowledge and school apps — all in Somali.', 'See all apps', 1],
        ];

        foreach ($ads as $i => [$advertiser, $title, $body, $cta, $priority]) {
            $seed = Str::slug($advertiser);
            SponsoredAd::create([
                'advertiser' => $advertiser,
                'logo'       => "https://api.dicebear.com/9.x/initials/png?seed={$seed}&size=96",
                'title'      => $title,
                'body'       => $body,
                'image'      => "https://picsum.photos/seed/ilays-ad{$i}/900/500",
                'cta_label'  => $cta,
                'url'        => 'https://kulmiss.com',
                'active'     => true,
                'priority'   => $priority,
                'starts_at'  => now()->subDays(3),
                'ends_at'    => now()->addDays(30),
            ]);
        }

        $this->command?->info('Created ' . count($ads) . ' sponsored cards.');
    }

    // ------------------------------------------------------------------
    // Study sessions (streaks, nights, Fridays, "people studied your set")
    // ------------------------------------------------------------------
    private function seedStudySessions($users, ?User $real): void
    {
        $sets = StudySet::where('visible_to', 'everyone')->get(['id', 'user_id']);
        if ($sets->isEmpty()) {
            return;
        }

        // Your sessions are on the sets you have progress on.
        $mine = StudySet::whereIn('id', $this->realStudiedSetIds)->get(['id', 'user_id']);

        $rows = [];
        $add = function (int $userId, Carbon $day, ?int $hour = null) use (&$rows, $sets, $mine, $real) {
            $set = ($real && $userId === $real->id && $mine->isNotEmpty())
                ? $mine->random()
                : $sets->random();
            $hour ??= collect([6, 8, 14, 16, 17, 19, 20, 21, 22, 23])->random();
            $rows[] = [
                'user_id'          => $userId,
                'study_set_id'     => $set->id,
                'set_owner_id'     => $set->user_id,
                'cards_count'      => rand(4, 25),
                'duration_seconds' => rand(60, 900),
                'local_date'       => $day->toDateString(),
                'local_hour'       => $hour,
                'weekday'          => $day->dayOfWeekIso,
                'created_at'       => $day->copy()->setTime($hour, rand(0, 59)),
            ];
        };

        foreach ($users as $u) {
            // A streak of 1–12 days ending recently, plus random days.
            $streak = rand(1, 12);
            $end = now()->subDays(rand(0, 5))->startOfDay();
            for ($d = 0; $d < $streak; $d++) {
                $add($u->id, $end->copy()->subDays($d));
            }
            for ($k = 0, $n = rand(3, 20); $k < $n; $k++) {
                $add($u->id, now()->subDays(rand(6, 60))->startOfDay());
            }
        }

        if ($real) {
            // You: a 7-day streak up to today, one late night, one early.
            for ($d = 0; $d < 7; $d++) {
                $add($real->id, now()->subDays($d)->startOfDay(), $d === 2 ? 23 : ($d === 4 ? 6 : null));
            }
        }

        foreach (array_chunk($rows, 500) as $chunk) {
            StudySession::insert($chunk);
        }

        $this->command?->info('Created ' . count($rows) . ' study sessions.');
    }

    // ------------------------------------------------------------------
    // Badges everyone has earned from all the above
    // ------------------------------------------------------------------
    private function seedAchievements($users, ?User $real): void
    {
        $service = app(AchievementService::class);
        $ids = $users->pluck('id')->push($real?->id)->filter();

        $total = 0;
        foreach ($ids as $id) {
            $total += count($service->check($id, AchievementService::METRICS, silent: true));
        }

        // Spread unlock dates over the past weeks so "recent" looks real.
        UserAchievement::query()->each(function (UserAchievement $ua) {
            $ua->update(['unlocked_at' => now()->subDays(rand(0, 40))->subHours(rand(0, 23))]);
        });

        // Your 3 newest badges also show up in your notifications.
        if ($real) {
            UserAchievement::where('user_id', $real->id)
                ->orderByDesc('unlocked_at')->take(3)->get()
                ->each(fn(UserAchievement $ua) => UserNotification::forceCreate([
                    'user_id'        => $real->id,
                    'actor_id'       => null,
                    'type'           => 'achievement',
                    'achievement_id' => $ua->achievement_id,
                    'created_at'     => $ua->unlocked_at,
                    'updated_at'     => $ua->unlocked_at,
                ]));
        }

        $this->command?->info("Awarded {$total} badges.");
    }

    // ------------------------------------------------------------------
    // Reports (below the auto-hide threshold, so nothing gets hidden)
    // ------------------------------------------------------------------
    private function seedReports($users): void
    {
        $reasons = ['spam', 'inappropriate', 'wrong_info', 'copyright', 'other'];
        $details = [
            null,
            'This looks copied from a textbook.',
            'Some of the answers are wrong.',
            'Not related to studying.',
            null,
        ];

        $targets = collect()
            ->concat(Post::whereIn('user_id', $users->pluck('id'))
                ->where('visible_to', 'everyone')->inRandomOrder()->limit(4)->get())
            ->concat(StudySet::whereIn('user_id', $users->pluck('id'))
                ->where('visible_to', 'everyone')->inRandomOrder()->limit(3)->get());

        $count = 0;
        foreach ($targets as $item) {
            // 1–2 reporters each, never the author.
            $reporters = $users->where('id', '!=', $item->user_id)->shuffle()->take(rand(1, 2));

            foreach ($reporters as $u) {
                $i = array_rand($reasons);
                Report::create([
                    'reporter_id'     => $u->id,
                    'reportable_type' => $item::class,
                    'reportable_id'   => $item->id,
                    'reason'          => $reasons[$i],
                    'details'         => $details[$i],
                    'status'          => 'pending',
                ]);
                $count++;
            }
        }

        $this->command?->info("Created {$count} pending reports (see Nova → Reports).");
    }

    /** Download $count photos; returns the ones that worked. */
    private function downloadImages(int $seed, int $count): array
    {
        $paths = [];
        for ($n = 0; $n < $count; $n++) {
            if ($path = $this->downloadImage($seed * 10 + $n)) {
                $paths[] = $path;
            }
        }
        return $paths;
    }

    /** Demo topics (reused if they already exist, e.g. from the migration). */
    private function seedTopics()
    {
        $names = [
            'Biology',
            'Chemistry',
            'Physics',
            'Maths',
            'English',
            'History',
            'Geography',
            'Islamic Studies',
            'Exam Tips',
            'Past Papers',
            'Form 4',
            'Form 3',
            'Study Group',
            'Motivation',
            'Revision',
            'National Exam',
        ];

        return collect($names)->map(fn($name) => Topic::firstOrCreate(
            ['slug' => Str::slug($name)],
            ['name' => $name, 'is_active' => true],
        )->id);
    }

    /** 0–3 random topics per post, so feeds and filters have something. */
    private function attachTopics(Post $post, $topicIds): void
    {
        $n = min(rand(0, 3), $topicIds->count());
        if ($n > 0) {
            $post->topics()->attach($topicIds->random($n)->all());
        }
    }

    /** post_images rows, in order (image_path keeps the first as a mirror). */
    private function attachImages(Post $post, array $paths): void
    {
        foreach ($paths as $pos => $path) {
            PostImage::create([
                'post_id'  => $post->id,
                'path'     => $path,
                'position' => $pos,
            ]);
        }
    }

    /** Random photo from picsum.photos; skipped (with the reason) if it fails. */
    private function downloadImage(int $i): ?string
    {
        try {
            // Laragon's PHP often lacks a CA bundle, so SSL checks fail
            // locally. Fine for a dev-only seeder; never do this in app code.
            $res = Http::withoutVerifying()
                ->timeout(20)
                ->connectTimeout(15)
                ->retry(3, 1000, throw: false) // flaky networks: 3 tries
                ->get("https://picsum.photos/seed/ilays{$i}/900/650");

            if (!$res->successful()) {
                $this->command?->warn("Image {$i} skipped: HTTP {$res->status()}");
                return null;
            }

            $path = "posts/demo_{$i}.jpg";
            Storage::disk('public')->put($path, $res->body());
            return $path;
        } catch (\Throwable $e) {
            $this->command?->warn("Image {$i} skipped: {$e->getMessage()}");
            return null;
        }
    }

    // ------------------------------------------------------------------
    // Content
    // ------------------------------------------------------------------
    private function setContent(): array
    {
        return [
            ['Cell Biology Basics', 'Parts of the cell and what they do.', [
                ['Nucleus', 'Controls the cell and contains DNA'],
                ['Mitochondria', 'Releases energy through respiration'],
                ['Ribosome', 'Makes proteins'],
                ['Cell membrane', 'Controls what enters and leaves the cell'],
                ['Chloroplast', 'Site of photosynthesis in plant cells'],
                ['Cell wall', 'Made of cellulose; supports plant cells'],
                ['Vacuole', 'Stores cell sap in plant cells'],
            ]],
            ['Periodic Table: First 20', 'Element symbols every chemistry student needs.', [
                ['H', 'Hydrogen'],
                ['He', 'Helium'],
                ['Li', 'Lithium'],
                ['C', 'Carbon'],
                ['N', 'Nitrogen'],
                ['O', 'Oxygen'],
                ['Na', 'Sodium'],
                ['Mg', 'Magnesium'],
                ['Cl', 'Chlorine'],
                ['Ca', 'Calcium'],
                ['K', 'Potassium'],
                ['S', 'Sulfur'],
            ]],
            ['Physics Formulas', 'Must-know formulas for the national exam.', [
                ['Speed', 'Distance ÷ time'],
                ['Force', 'Mass × acceleration'],
                ['Density', 'Mass ÷ volume'],
                ['Work done', 'Force × distance'],
                ['Power', 'Work ÷ time'],
                ["Ohm's law", 'V = I × R'],
                ['Pressure', 'Force ÷ area'],
                ['Kinetic energy', '½ × m × v²'],
            ]],
            ['Somali History Key Dates', 'Important events every student should know.', [
                ['1 July 1960', 'Independence and union of the north and south'],
                ['26 June 1960', 'British Somaliland gains independence'],
                ['1972', 'Somali script officially adopted (Latin alphabet)'],
                ['Mogadishu', 'Capital city of Somalia'],
                ['Aden Abdulle Osman', 'First President of Somalia'],
                ['Somali Youth League', 'Leading independence movement, founded 1943'],
            ]],
            ['English Vocabulary', 'Words from the Form 4 reader.', [
                ['Abundant', 'Existing in large quantities'],
                ['Reluctant', 'Unwilling and hesitant'],
                ['Diligent', 'Hard-working and careful'],
                ['Ambiguous', 'Having more than one meaning'],
                ['Resilient', 'Able to recover quickly'],
                ['Meticulous', 'Showing great attention to detail'],
                ['Candid', 'Truthful and straightforward'],
                ['Inevitable', 'Certain to happen'],
            ]],
            ['Climate & Weather', 'Terms for the geography climate chapter.', [
                ['Climate', 'Average weather over a long period'],
                ['Humidity', 'Amount of water vapour in the air'],
                ['Monsoon', 'Seasonal wind bringing heavy rain'],
                ['Drought', 'Long period with little or no rain'],
                ['Isotherm', 'Line joining places of equal temperature'],
                ['Precipitation', 'Rain, snow, sleet or hail'],
            ]],
            ['Algebra Rules', 'Quick rules for simplifying expressions.', [
                ['a² − b²', '(a + b)(a − b)'],
                ['(a + b)²', 'a² + 2ab + b²'],
                ['aᵐ × aⁿ', 'aᵐ⁺ⁿ'],
                ['aᵐ ÷ aⁿ', 'aᵐ⁻ⁿ'],
                ['a⁰', '1'],
                ['Quadratic formula', 'x = (−b ± √(b² − 4ac)) / 2a'],
            ]],
            ['Human Body Systems', 'Organs and what they do.', [
                ['Heart', 'Pumps blood around the body'],
                ['Lungs', 'Site of gas exchange'],
                ['Kidneys', 'Filter blood and make urine'],
                ['Liver', 'Breaks down toxins and makes bile'],
                ['Small intestine', 'Absorbs digested food'],
                ['Brain', 'Controls the nervous system'],
            ]],
            ['Five Pillars of Islam', 'The pillars and their meaning.', [
                ['Shahada', 'Declaration of faith'],
                ['Salah', 'Five daily prayers'],
                ['Zakat', 'Giving to those in need'],
                ['Sawm', 'Fasting in Ramadan'],
                ['Hajj', 'Pilgrimage to Makkah'],
            ]],
            ['Acids & Bases', 'Chemistry revision.', [
                ['Acid', 'pH below 7; turns blue litmus red'],
                ['Base', 'pH above 7; turns red litmus blue'],
                ['Neutralisation', 'Acid + base → salt + water'],
                ['Indicator', 'Substance that changes colour with pH'],
                ['Hydrochloric acid', 'HCl'],
                ['Sodium hydroxide', 'NaOH'],
            ]],
            ['Business Studies Terms', 'Key words for the commerce paper.', [
                ['Profit', 'Revenue minus costs'],
                ['Capital', 'Money used to start a business'],
                ['Invoice', 'Bill sent to a customer'],
                ['Wholesaler', 'Buys in bulk and sells to retailers'],
                ['Inflation', 'General rise in prices over time'],
                ['Budget', 'Plan of income and spending'],
            ]],
            ['Light & Optics', 'Reflection, refraction and lenses.', [
                ['Reflection', 'Light bouncing off a surface'],
                ['Refraction', 'Bending of light between materials'],
                ['Focal length', 'Distance from lens to focal point'],
                ['Convex lens', 'Converges light rays'],
                ['Concave lens', 'Diverges light rays'],
                ['Speed of light', '3 × 10⁸ m/s'],
            ]],
            ['Arabic Basics', 'Everyday words and greetings.', [
                ['Marhaban', 'Hello'],
                ['Shukran', 'Thank you'],
                ['Kitab', 'Book'],
                ['Madrasa', 'School'],
                ['Qalam', 'Pen'],
                ["Ma'a salama", 'Goodbye'],
            ]],
            ['Computer Studies Intro', 'Hardware and software basics.', [
                ['CPU', 'Processes instructions; the brain of the computer'],
                ['RAM', 'Temporary memory used while running programs'],
                ['Operating system', 'Software that manages the computer'],
                ['Input device', 'Keyboard, mouse, scanner'],
                ['Output device', 'Monitor, printer, speakers'],
                ['Hard drive', 'Permanent storage for files'],
            ]],
            ['Photosynthesis', 'How plants make food.', [
                ['Photosynthesis', 'Plants make glucose using light'],
                ['Chlorophyll', 'Green pigment that absorbs light'],
                ['Word equation', 'Carbon dioxide + water → glucose + oxygen'],
                ['Stomata', 'Pores in leaves for gas exchange'],
                ['Limiting factor', 'Light, CO₂ or temperature'],
            ]],
            ['Forces & Motion', 'Newton’s laws and motion terms.', [
                ["Newton's 1st law", 'An object stays at rest or moves steadily unless a force acts'],
                ["Newton's 2nd law", 'F = m × a'],
                ["Newton's 3rd law", 'Every action has an equal and opposite reaction'],
                ['Velocity', 'Speed in a given direction'],
                ['Acceleration', 'Change in velocity ÷ time'],
                ['Friction', 'Force that opposes motion'],
            ]],
            ['Geometry Basics', 'Shapes, angles and area.', [
                ['Area of a circle', 'πr²'],
                ['Circumference', '2πr'],
                ['Area of a triangle', '½ × base × height'],
                ['Angles in a triangle', 'Add up to 180°'],
                ['Pythagoras', 'a² + b² = c²'],
                ['Right angle', 'Exactly 90°'],
            ]],
            ['Africa Geography', 'Countries, capitals and features.', [
                ['Nairobi', 'Capital of Kenya'],
                ['Addis Ababa', 'Capital of Ethiopia'],
                ['Djibouti', 'Capital of Djibouti'],
                ['Nile', 'Longest river in Africa'],
                ['Sahara', 'Largest hot desert in the world'],
                ['Kilimanjaro', 'Highest mountain in Africa'],
            ]],
            ['Somali Grammar (Naxwe)', 'Basic grammar terms.', [
                ['Magac', 'Noun'],
                ['Fal', 'Verb'],
                ['Tilmaame', 'Adjective'],
                ['Magac-u-yaal', 'Pronoun'],
                ['Weer', 'Sentence'],
            ]],
            ['Electricity', 'Circuits and components.', [
                ['Current', 'Flow of charge, measured in amps'],
                ['Voltage', 'Potential difference, measured in volts'],
                ['Resistance', 'Opposition to current, measured in ohms'],
                ['Series circuit', 'One path for current'],
                ['Parallel circuit', 'More than one path for current'],
                ['Fuse', 'Melts to protect a circuit'],
            ]],
            ['Genetics', 'DNA, genes and inheritance.', [
                ['DNA', 'Molecule that carries genetic information'],
                ['Gene', 'Section of DNA coding for a protein'],
                ['Allele', 'Different version of a gene'],
                ['Dominant', 'Allele expressed with one copy'],
                ['Recessive', 'Allele expressed only with two copies'],
                ['Chromosome', 'Long coiled strand of DNA'],
            ]],
            ['Statistics Basics', 'Averages and data.', [
                ['Mean', 'Sum of values ÷ number of values'],
                ['Median', 'Middle value when ordered'],
                ['Mode', 'Most common value'],
                ['Range', 'Largest minus smallest value'],
                ['Probability', 'Chance of an event, from 0 to 1'],
            ]],
            ['World War II', 'Key facts for history.', [
                ['1939', 'War begins in Europe'],
                ['1945', 'War ends'],
                ['Allies', 'UK, USA, USSR and others'],
                ['Axis', 'Germany, Italy and Japan'],
                ['United Nations', 'Founded in 1945 to keep peace'],
            ]],
            ['Chemical Bonding', 'Ionic, covalent and metallic.', [
                ['Ionic bond', 'Transfer of electrons between atoms'],
                ['Covalent bond', 'Sharing of electrons'],
                ['Metallic bond', 'Sea of delocalised electrons'],
                ['Ion', 'Atom that has gained or lost electrons'],
                ['Molecule', 'Two or more atoms bonded together'],
            ]],
            ['Ecology', 'Living things and their environment.', [
                ['Ecosystem', 'Living things and their environment'],
                ['Producer', 'Makes its own food, e.g. plants'],
                ['Consumer', 'Eats other organisms'],
                ['Decomposer', 'Breaks down dead material'],
                ['Food chain', 'Shows who eats whom'],
                ['Habitat', 'Where an organism lives'],
            ]],
            ['Accounting Basics', 'Terms for the accounts paper.', [
                ['Asset', 'Something the business owns'],
                ['Liability', 'Something the business owes'],
                ['Debit', 'Left side of an account'],
                ['Credit', 'Right side of an account'],
                ['Balance sheet', 'Shows assets, liabilities and capital'],
            ]],
            ['English Grammar', 'Parts of speech and tenses.', [
                ['Noun', 'Name of a person, place or thing'],
                ['Verb', 'Action or state word'],
                ['Adverb', 'Describes a verb'],
                ['Preposition', 'Shows position, e.g. on, under'],
                ['Past perfect', 'had + past participle'],
                ['Conjunction', 'Joins clauses, e.g. and, but'],
            ]],
            ['Seerah Highlights', 'Key events in the life of the Prophet ﷺ.', [
                ['Year of the Elephant', 'Year of the Prophet’s ﷺ birth'],
                ['Hijrah', 'Migration from Makkah to Madinah'],
                ['Badr', 'First major battle, 2 AH'],
                ['Treaty of Hudaybiyyah', 'Peace treaty with Quraysh, 6 AH'],
                ['Conquest of Makkah', '8 AH'],
            ]],
        ];
    }

    private function postContent(): array
    {
        return [
            'Just finished revising the whole biology syllabus 🙌 Who else is starting past papers this week?',
            'Tip: make flashcards for every formula in physics. Saved me so much time before the mock exam.',
            'Study group at the library tomorrow after Asr. Chemistry acids & bases. Everyone welcome!',
            'Does anyone have good notes on the Somali independence chapter? Mine are a mess 😅',
            'My desk setup for the exam season. Coffee, notes, and zero distractions.',
            '30 days until the national exam. We can do this 💪',
            'Finally understood the quadratic formula after watching it explained three different ways.',
            'Reminder: take breaks! 25 minutes study, 5 minutes rest. It actually works.',
            'Shared my Cell Biology set, go check it out and tell me if I missed anything.',
            'Early morning revision hits different ☀️',
            'Which is harder for you: chemistry or physics? I think chemistry.',
            'Got 18/20 on the practice test today. Flashcards are the secret 🔥',
            "Anyone else struggling with English vocabulary? Let's quiz each other.",
            'Beautiful evening to finish the geography chapter.',
            'Past paper 2019 was so much harder than 2020. Be ready!',
            'Made a new set for Islamic Studies. Short but covers the basics.',
            'Library is full today, everyone is serious now 📚',
            'Maths tip: write the formula first, then plug in the numbers. Fewer silly mistakes.',
            'Group photo from our study circle last weekend!',
            'Good luck to everyone sitting exams this month. Kulligeen waan guuleysan doonnaa 🤲',
            'Genetics finally makes sense. Dominant vs recessive is easy once you draw the Punnett square.',
            'Who wants to start a WhatsApp group for Form 4 maths?',
            'Revision snack of the day: dates and tea ☕',
            'Tried the Pomodoro method for a week. 10/10 would recommend.',
            'Electricity chapter is tough. Series vs parallel circuits trips me up every time.',
            "Don't forget: past papers are the best teachers.",
            'Just made a set on World War II, 5 key facts you must know.',
            "Anyone know a good way to memorise the periodic table? I'm on element 12 😂",
            'Sunset walk after a long day of accounting revision.',
            "Teacher said this year's exam will focus on algebra. Practice, practice, practice!",
            'Studying with friends > studying alone. Change my mind.',
            'Finished all my English grammar flashcards. Onto literature next.',
            'My notes for the ecology chapter. Food chains everywhere 🌿',
            'Can someone explain refraction in simple words?',
            'Alhamdulillah, got my mock exam results back. Hard work pays off!',
            'Morning motivation: small progress every day adds up.',
            'Who else studies better at night? 🌙',
            'New set: Africa capitals. Test yourself!',
            'The statistics chapter is surprisingly fun. Mean, median, mode 🎯',
            'Remember to sleep well before the exam. Your brain needs it.',
        ];
    }
}
