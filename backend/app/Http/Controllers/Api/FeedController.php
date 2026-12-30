<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\FlashcardProgress;
use App\Models\Post;
use App\Models\SponsoredAd;
use App\Models\StudySet;
use App\Models\Topic;
use App\Models\User;
use App\Models\UserBlock;
use App\Services\InterestService;
use App\Services\ReviewScheduler;
use App\Services\StreakService;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class FeedController extends Controller
{
    use ApiLogging;

    private const AUTHOR = 'user:id,name,photo,premium_until';

    /**
     * Discover feed, newest first.
     * GET /api/v1/feed?type=all|posts|sets&topic=<slug>&before=<ISO>&limit=
     *
     * - Without a topic: other users' PUBLIC posts and sets.
     * - With a topic: every PUBLIC post and set in that topic, yours included.
     *
     * Cursor-paged: pass the previous page's next_before to get older items.
     *
     * Every item has a "score" (higher = more your thing): your topics,
     * authors you like, likes/size and freshness. The app sorts each page
     * by it, so paging by date still works.
     */
    public function index(Request $request)
    {
        $validator = Validator::make($request->query(), [
            'type'   => 'nullable|in:all,posts,sets',
            'topic'  => 'nullable|string|max:60',
            'before' => 'nullable|string|max:80',
            'limit'  => 'nullable|integer|min:1|max:50',
        ]);
        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        try {
            $type   = $request->query('type', 'all');
            $topic  = $request->query('topic');
            $limit  = (int) $request->query('limit', 20);
            $me     = $request->user()->id;

            // Paging cursor from next_before: "time|lastPostId|lastSetId".
            // Items made in the same second as the end of a page aren't
            // skipped: at that second only ids below the last shown follow.
            // A plain time (older answers) keeps the old "older than" rule.
            [$before, $beforePost, $beforeSet, $exact] = $this->cursor($request->query('before'));
            $older = fn ($q, ?int $lastId) => $q->where(fn ($w) => $w
                ->where('created_at', '<', $before)
                ->when($exact, fn ($w) => $w->orWhere(fn ($e) => $e
                    ->where('created_at', $before)
                    ->when($lastId, fn ($x) => $x->where('id', '<', $lastId)))));

            // Same topic condition for posts and sets.
            $inTopic = fn($q) => $q->whereHas(
                'topics',
                fn($t) => $t->where('slug', $topic)->where('is_active', true)
            );

            // General feed: other people's content from visible authors.
            // Topic page: everything in the topic, including your own
            // (even if you're an admin — others still never see admins').
            $whose = fn($q) => $topic
                ? $q->notBlockedFor($me)->where(fn($w) => $w->fromVisibleAuthors()->orWhere('user_id', $me))
                : $q->notBlockedFor($me)->fromVisibleAuthors()->where('user_id', '!=', $me);

            // posts_enabled / sets_enabled = 0 in configs: that kind is
            // left out, even for older app versions that still ask for it.
            $wantPosts = in_array($type, ['all', 'posts']) && $this->postsEnabled();
            $wantSets  = in_array($type, ['all', 'sets']) && $this->setsEnabled();

            $posts = $wantPosts
                ? Post::query()
                ->tap($whose)
                ->withLikeInfo($me)
                ->where('visible_to', 'everyone')
                ->when($topic, $inTopic)
                ->when($before, fn($q) => $older($q, $beforePost))
                ->with(self::AUTHOR)
                ->latest()
                ->orderByDesc('id')
                ->limit($limit)
                ->get()
                ->map(fn($p) => ['type' => 'post', 'created_at' => $p->created_at, 'post' => $p])
                : collect();

            $sets = $wantSets
                ? StudySet::query()
                ->tap($whose)
                ->where('visible_to', 'everyone')
                ->when($topic, $inTopic)
                ->when($before, fn($q) => $older($q, $beforeSet))
                ->with(self::AUTHOR)
                ->withCount('flashcards')
                ->latest()
                ->orderByDesc('id')
                ->limit($limit)
                ->get()
                ->map(fn($s) => ['type' => 'set', 'created_at' => $s->created_at, 'set' => $s])
                : collect();

            // Merge both streams, keep the newest $limit overall. Fixed order
            // (newest, then posts before sets, then higher id) so the
            // paging cursor always matches what was shown.
            $items = $posts->concat($sets)
                ->sort(fn ($a, $b) => [$b['created_at']->getTimestamp(), $a['type'] === 'set', $this->itemId($b)]
                    <=> [$a['created_at']->getTimestamp(), $b['type'] === 'set', $this->itemId($a)])
                ->take($limit)
                ->values();

            // How much this user should like each item.
            $interests = app(InterestService::class);
            $myTopics  = $interests->topics($me);
            $myAuthors = $interests->authors($me);
            $items = $items->map(function ($it) use ($interests, $myTopics, $myAuthors) {
                $m = $it['post'] ?? $it['set'];
                $engage = $it['type'] === 'post'
                    ? log1p($m->likes_count ?? 0) / 3
                    : log1p($m->flashcards_count ?? 0) / 4;

                $it['score'] = round(
                    2.5 * $interests->topicMatch($m->topics, $myTopics)
                        + 1.5 * $interests->authorMatch($m->user_id, $myAuthors)
                        + 1.0 * min($engage, 1)
                        + 1.5 * $this->freshness($it['created_at']),
                    3
                );

                return $it;
            });

            // Opening a topic page counts as interest in it.
            if ($topic && !$before) {
                $topicId = Topic::where('slug', $topic)->value('id');
                if ($topicId) {
                    InterestService::logSearch($me, null, $topicId);
                }
            }

            $nextBefore = $items->count() === $limit
                ? $this->nextCursor($items, $exact ? $before : null, $beforePost, $beforeSet)
                : null;

            $this->debug($request, 'FEED', 'Feed page served', [
                'type'  => $type,
                'topic' => $topic,
                'items' => $items->count(),
                'more'  => $nextBefore !== null,
            ]);

            return response()->json([
                'status' => true,
                'data'    => [
                    'items'       => $items,
                    'next_before' => $nextBefore,
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'FEED', $e, [], 'Failed to load feed');
        }
    }

    /**
     * Home screen sections, ranked for this user (see InterestService):
     * their topics and favourite authors first, then what's popular and
     * fresh. No randomness here, so rows only change when the data does;
     * the app adds a light shuffle on pull-to-refresh.
     * GET /api/v1/home?today=YYYY-MM-DD
     *
     * today: the phone's date, for the streak and the daily goal. Missing
     * (older apps) or more than a day off = the server's date.
     */
    public function home(Request $request)
    {
        try {
            $me = $request->user()->id;

            // Sets turned off: no set sections, only sponsored cards.
            if (!$this->setsEnabled()) {
                return response()->json([
                    'status' => true,
                    'data'    => [
                        'jump_back_in'    => [],
                        'others_studying' => [],
                        'popular_sets'    => [],
                        'creators'        => [],
                        'quick_quiz'      => null,
                        'my_topics'       => [],
                        'topics'          => [],
                        'top_topic'       => null,
                        'streak'          => 0,
                        'review'          => ['due' => 0],
                        'today'           => $this->today($request)['today'],
                        'sponsored'       => rescue(fn() => SponsoredAd::forHome(), collect(), false),
                    ],
                ]);
            }

            // "Jump back in": sets you've started studying (yours or public),
            // with your progress counts, most recently studied first.
            $byStatus = fn(string $status) => fn($q) => $q->whereHas(
                'progress',
                fn($p) => $p->where('user_id', $me)->where('status', $status)
            );


            $jumpBackIn = StudySet::query()
                ->select('study_sets.*')
                ->where(fn($q) => $q->where('user_id', $me)->orWhere('visible_to', 'everyone'))
                ->notBlockedFor($me)
                // Start from what YOU studied (indexed by user) instead of
                // asking every public set "did this user study you?".
                ->where(fn($q) => $q
                    ->whereIn('study_sets.id', FlashcardProgress::query()
                        ->join('flashcards', 'flashcards.id', '=', 'flashcard_progress.flashcard_id')
                        ->where('flashcard_progress.user_id', $me)
                        ->select('flashcards.study_set_id'))
                    // A set you reset stays here (with 0 progress) until
                    // newer sets push it out.
                    ->orWhereIn('study_sets.id', DB::table('study_set_resets')
                        ->where('user_id', $me)
                        ->select('study_set_id')))
                ->with(self::AUTHOR)
                ->withCount([
                    'flashcards',
                    'flashcards as mastered_count' => $byStatus('mastered'),
                    'flashcards as learning_count' => $byStatus('learning'),
                ])
                ->addSelect([
                    'last_progress_at' => FlashcardProgress::select('flashcard_progress.updated_at')
                        ->join('flashcards', 'flashcards.id', '=', 'flashcard_progress.flashcard_id')
                        ->whereColumn('flashcards.study_set_id', 'study_sets.id')
                        ->where('flashcard_progress.user_id', $me)
                        ->latest('flashcard_progress.updated_at')
                        ->limit(1),
                    'last_reset_at' => DB::table('study_set_resets')
                        ->select('reset_at')
                        ->whereColumn('study_set_resets.study_set_id', 'study_sets.id')
                        ->where('study_set_resets.user_id', $me)
                        ->limit(1),
                ])
                // Latest of: last card studied, last reset (works in MySQL and SQLite).
                ->orderByRaw("CASE WHEN COALESCE(last_progress_at, '') >= COALESCE(last_reset_at, '') THEN last_progress_at ELSE last_reset_at END DESC")
                ->limit(6)
                ->get()
                ->makeHidden(['last_progress_at', 'last_reset_at']);

            // What this user likes (topics + authors), for ranking.
            $interests = app(InterestService::class);
            $myTopics  = $interests->topics($me);
            $myAuthors = $interests->authors($me);
            $likes = fn(StudySet $s) => 2.5 * $interests->topicMatch($s->topics, $myTopics)
                + 1.5 * $interests->authorMatch($s->user_id, $myAuthors);

            // "What others are studying": 30 freshest public sets from
            // others, the 10 that suit you best (fresh ones still win ties).
            $othersStudying = $this->publicSetsFromOthers($me)
                ->orderByDesc('updated_at')
                ->orderByDesc('id')
                ->limit(30)
                ->get()
                ->sortByDesc(fn($s) => $likes($s) + 1.5 * $this->freshness($s->updated_at))
                ->take(10)
                ->values();

            // "Popular flashcard sets": sets the most people studied in
            // the last 30 days (3+ cards), not already shown above, with
            // your topics pushed up.
            $popularSets = $this->popularSets($me, $othersStudying->pluck('id'))
                ->sortByDesc(fn($s) => $likes($s) + log1p((int) $s->learners))
                ->take(10)
                ->values();

            // "Because you like <topic>": your favourite topic that has
            // at least 3 public sets from others.
            $topTopics = $interests->topTopics($me);
            $topTopic = null;
            foreach ($topTopics->take(3) as $t) {
                $inTopic = $this->publicSetsFromOthers($me)
                    ->whereHas('topics', fn($q) => $q->where('topics.id', $t->id))
                    ->addSelect(['learners' => $this->learnersQuery()])
                    ->orderByDesc('learners')
                    ->orderByDesc('updated_at')
                    ->limit(10)
                    ->get();
                if ($inTopic->count() >= 3) {
                    $topTopic = ['topic' => $t, 'sets' => $inTopic];
                    break;
                }
            }

            // "Top creators": people with the most public sets. Same list
            // for everyone, so it's counted once every 10 minutes and
            // each user just drops themselves (and blocked people) from it.
            $hidden = UserBlock::idsHiddenFrom($me);
            $creators = Cache::remember('home:top_creators', 600, fn() => User::select('id', 'name', 'photo', 'premium_until')
                ->visibleToPublic()
                ->withCount(['studySets as sets_count' => fn($q) => $q->where('visible_to', 'everyone')])
                ->whereHas('studySets', fn($q) => $q->where('visible_to', 'everyone'))
                ->orderByDesc('sets_count')
                ->orderBy('id')
                ->limit(11)
                ->get())
                ->where('id', '!=', $me)
                ->whereNotIn('id', $hidden)
                ->take(10)
                ->values();

            // "Quick quiz": 3 multiple-choice questions from one public set,
            // from your topics when possible.
            $quickQuiz = $this->quickQuiz($me, $hidden, array_slice(array_keys($myTopics), 0, 5));

            // Sponsored cards: live ads only. A failure here must never
            // break the home screen, so it falls back to none.
            try {
                $sponsored = SponsoredAd::forHome();
            } catch (\Throwable $e) {
                $this->debug($request, 'HOME', 'Sponsored ads skipped', ['error' => $e->getMessage()]);
                $sponsored = collect();
            }

            $today = $this->today($request);

            $this->debug($request, 'HOME', 'Home sections served', [
                'jump_back_in'    => $jumpBackIn->count(),
                'others_studying' => $othersStudying->count(),
                'popular_sets'    => $popularSets->count(),
                'creators'        => $creators->count(),
                'quick_quiz'      => $quickQuiz ? $quickQuiz['set']->id : null,
                'top_topic'       => $topTopic ? $topTopic['topic']->slug : null,
                'my_topics'       => count($myTopics),
                'sponsored'       => $sponsored->count(),
            ]);

            return response()->json([
                'status' => true,
                'data'    => [
                    'jump_back_in'    => $jumpBackIn,
                    'others_studying' => $othersStudying,
                    'popular_sets'    => $popularSets,
                    'creators'        => $creators,
                    'quick_quiz'      => $quickQuiz,
                    // Your topic slugs, best first (app ranks the feed with them).
                    'my_topics'       => array_keys($myTopics),
                    // Same, as chips: id, name, slug.
                    'topics'          => $topTopics,
                    'top_topic'       => $topTopic,
                    'streak'          => $today['streak'],
                    // Cards to review today (see GET /review).
                    'review'          => ['due' => ReviewScheduler::dueCount($me)],
                    'today'           => $today['today'],
                    'sponsored'       => $sponsored,
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'HOME', $e, [], 'Failed to load home');
        }
    }

    /**
     * Public profile header.
     * GET /api/v1/users/{id}
     */
    public function profile(Request $request, $id)
    {
        try {
            $isMe = $request->user()->id === (int) $id;

            // Hidden users (admins) don't exist to anyone but themselves,
            // and people who blocked each other don't exist to each other.
            $user = User::select('id', 'name', 'photo', 'premium_until')
                ->when(!$isMe, fn($q) => UserBlock::hide($q->visibleToPublic(), 'users.id', $request->user()->id))
                ->find($id);
            if (!$user) {
                return response()->json(['status' => false, 'message' => 'User not found'], 404);
            }

            return response()->json([
                'status' => true,
                'data'    => [
                    'id'          => $user->id,
                    'name'        => $user->name,
                    'photo'       => $user->photo,
                    'is_premium'  => $user->is_premium,
                    'is_me'       => $isMe,
                    'sets_count'  => $this->setsEnabled()
                        ? $this->visibleTo(StudySet::query(), $user->id, $request->user()->id)->count()
                        : 0,
                    'posts_count' => $this->postsEnabled()
                        ? $this->visibleTo(Post::query(), $user->id, $request->user()->id)->count()
                        : 0,
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'USER_PROFILE', $e, [], 'Failed to load profile');
        }
    }

    /**
     * A user's sets — public only, unless it's your own profile.
     * GET /api/v1/users/{id}/sets
     */
    public function sets(Request $request, $id)
    {
        try {
            if (!$this->setsEnabled()) {
                return response()->json(['status' => true, 'data' => []]);
            }

            $sets = $this->visibleTo(StudySet::query(), (int) $id, $request->user()->id)
                ->with(self::AUTHOR)
                ->withCount('flashcards')
                ->latest()
                ->orderByDesc('id') // same-second items: stable pages
                ->paginate(max(1, min((int) $request->query('per_page', 20), 50)));

            return response()->json(['status' => true, 'data' => $sets->items()]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'USER_SETS', $e, [], 'Failed to load sets');
        }
    }

    /**
     * A user's posts — public only, unless it's your own profile.
     * GET /api/v1/users/{id}/posts
     */
    public function posts(Request $request, $id)
    {
        try {
            $me = $request->user()->id;

            if (!$this->postsEnabled()) {
                return response()->json(['status' => true, 'data' => []]);
            }

            $posts = $this->visibleTo(Post::query(), (int) $id, $me)
                ->withLikeInfo($me)
                ->with(self::AUTHOR)
                ->latest()
                ->orderByDesc('id') // same-second items: stable pages
                ->paginate(max(1, min((int) $request->query('per_page', 20), 50)));

            return response()->json(['status' => true, 'data' => $posts->items()]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'USER_POSTS', $e, [], 'Failed to load posts');
        }
    }

    /**
     * One public set from someone else (4+ cards) turned into 3 questions:
     * show the term, pick the right definition out of 4.
     *
     * Seeded by day + user, so the quiz stays the same all day for this
     * user (no reshuffling on refresh) and changes tomorrow.
     */
    private function quickQuiz(int $me, array $hidden, array $topicSlugs = []): ?array
    {
        $seed = crc32(now()->toDateString() . ':' . $me);

        // Public sets with 4+ cards (id => owner), counted once every
        // 10 minutes for everyone; then this user's own sets are dropped,
        // and those of blocked people ($hidden).
        $candidates = collect(Cache::remember('home:quiz_candidates', 600, fn() => StudySet::fromVisibleAuthors()
            ->where('visible_to', 'everyone')
            ->has('flashcards', '>=', 4)
            ->orderBy('id')
            ->pluck('user_id', 'id')
            ->all()))
            ->reject(fn($ownerId) => (int) $ownerId === $me || in_array((int) $ownerId, $hidden, true))
            ->keys()
            ->values();

        if ($candidates->isEmpty()) {
            return null;
        }

        // Prefer sets in your topics, if any qualify.
        if ($topicSlugs) {
            $mine = StudySet::whereIn('id', $candidates)
                ->whereHas('topics', fn($q) => $q->whereIn('slug', $topicSlugs))
                ->orderBy('id')
                ->pluck('id');
            if ($mine->isNotEmpty()) {
                $candidates = $mine->values();
            }
        }

        // Checked again: the cached list can be 10 minutes old.
        $set = StudySet::fromVisibleAuthors()
            ->where('visible_to', 'everyone')
            ->with(self::AUTHOR)
            ->withCount('flashcards')
            ->find($candidates[$seed % $candidates->count()]);

        // Deleted or made private since the list was cached.
        if (!$set) {
            return null;
        }

        $cards = $set->flashcards()->get(['id', 'term', 'definition']);

        $questions = $cards->shuffle($seed)
            ->take(3)
            ->values()
            ->map(function ($card, $i) use ($cards, $seed) {
                // Not the other meanings of the same term: those are right too.
                // Compared as text: for PHP "07" == "7".
                $wrong = $cards->where('id', '!=', $card->id)
                    ->where('term', '!==', $card->term)
                    ->pluck('definition')
                    ->uniqueStrict()
                    ->reject(fn($d) => $d === $card->definition)
                    ->shuffle($seed + $i)
                    ->take(3);

                $options = $wrong->push($card->definition)
                    ->shuffle($seed + $i + 100)
                    ->values();

                return [
                    'flashcard_id' => $card->id,
                    'prompt'       => $card->term,
                    'options'      => $options,
                    'answer_index' => $options->search($card->definition, strict: true),
                ];
            });

        return ['set' => $set, 'questions' => $questions];
    }

    /** Public sets from other (visible) people, with author + card count. */
    private function publicSetsFromOthers(int $me)
    {
        return StudySet::fromVisibleAuthors()
            ->notBlockedFor($me)
            ->select('study_sets.*')
            ->where('visible_to', 'everyone')
            ->where('user_id', '!=', $me)
            ->with(self::AUTHOR)
            ->withCount('flashcards');
    }

    /**
     * Up to 30 public sets from others (3+ cards, not in $exclude): most
     * learners in the last 30 days first, then most cards, then newest id.
     *
     * Learners are counted for all sets in ONE grouped pass over recent
     * sessions (not one count per public set). Sets nobody studied
     * recently only fill up the list when fewer than 30 were studied.
     */
    private function popularSets(int $me, $exclude)
    {
        $learners = DB::table('study_sessions')
            ->join('study_sets as owner', 'owner.id', '=', 'study_sessions.study_set_id')
            ->where('study_sessions.created_at', '>=', now()->subDays(30))
            ->whereColumn('study_sessions.user_id', '!=', 'owner.user_id')
            ->groupBy('study_sessions.study_set_id')
            ->select('study_sessions.study_set_id')
            ->selectRaw('count(distinct study_sessions.user_id) as learners');

        $studied = $this->publicSetsFromOthers($me)
            ->whereNotIn('study_sets.id', $exclude)
            ->has('flashcards', '>=', 3)
            ->joinSub($learners, 'recent', 'recent.study_set_id', '=', 'study_sets.id')
            ->addSelect('recent.learners')
            ->orderByDesc('recent.learners')
            ->orderByDesc('flashcards_count')
            ->orderByDesc('study_sets.id')
            ->limit(30)
            ->get();

        if ($studied->count() >= 30) {
            return $studied;
        }

        // Fewer than 30 studied recently: fill up with the rest (0 learners).
        $rest = $this->publicSetsFromOthers($me)
            ->whereNotIn('study_sets.id', collect($exclude)->merge($studied->pluck('id')))
            ->has('flashcards', '>=', 3)
            ->whereNotIn('study_sets.id', DB::query()->fromSub($learners, 'r')->select('r.study_set_id'))
            ->addSelect(DB::raw('0 as learners'))
            ->orderByDesc('flashcards_count')
            ->orderByDesc('study_sets.id')
            ->limit(30 - $studied->count())
            ->get();

        return $studied->concat($rest)->values();
    }

    /** Subquery: different people (not the owner) who studied the set in 30 days. */
    private function learnersQuery()
    {
        return DB::table('study_sessions')
            ->selectRaw('count(distinct study_sessions.user_id)')
            ->whereColumn('study_sessions.study_set_id', 'study_sets.id')
            ->whereColumn('study_sessions.user_id', '!=', 'study_sets.user_id')
            ->where('study_sessions.created_at', '>=', now()->subDays(30));
    }

    /** 1 for brand new, 0.5 after 2 days, fading slowly after that. */
    private function freshness($date): float
    {
        if (!$date) {
            return 0;
        }
        $hours = abs(Carbon::parse($date)->diffInHours(now()));

        return 1 / (1 + $hours / 48);
    }

    /** The streak, and the "today" block: daily goal, progress and freezes. */
    private function today(Request $request): array
    {
        $me    = $request->user();
        $today = now()->toDateString();

        $sent = $request->query('today');
        if (is_string($sent) && Carbon::hasFormat($sent, 'Y-m-d')
            && abs(Carbon::parse($sent)->diffInDays(now()->startOfDay(), false)) <= 1) {
            $today = $sent;
        }

        $streaks = app(StreakService::class);
        $summary = $streaks->summary($me->id, $today);

        return [
            'streak' => $summary['streak'],
            'today'  => [
                'date'                  => $today,
                'goal'                  => $me->daily_goal,
                'done'                  => $streaks->cardsOn($me->id, $today),
                'freezes_left'          => $summary['freezes_left'],
                'freeze_used_this_week' => $summary['freeze_used_this_week'],
            ],
        ];
    }

    /** posts_enabled config row; missing = on. */
    private function postsEnabled(): bool
    {
        return Config::getBool('posts_enabled', true);
    }

    /** sets_enabled config row; missing = on. */
    private function setsEnabled(): bool
    {
        return Config::getBool('sets_enabled', true);
    }

    /**
     * Owner sees everything; everyone else sees only public items,
     * and nothing at all from hidden users (admins) or across a block.
     */
    private function visibleTo($query, int $userId, int $me)
    {
        return $query->where('user_id', $userId)
            ->when($userId !== $me, fn($q) => $q->where('visible_to', 'everyone')->fromVisibleAuthors()->notBlockedFor($me));
    }

    /** The post or set id of a feed item. */
    private function itemId(array $item): int
    {
        return ($item['post'] ?? $item['set'])->id;
    }

    /**
     * Reads ?before=. Returns [time, last post id, last set id, exact]:
     * exact = the new "time|post|set" cursor (same-second items handled).
     */
    private function cursor(?string $raw): array
    {
        if (blank($raw)) {
            return [null, null, null, false];
        }

        $parts = explode('|', $raw);
        try {
            $time = Carbon::parse($parts[0]);
        } catch (\Throwable) {
            return [null, null, null, false];
        }
        $id = fn (int $i) => isset($parts[$i]) && ctype_digit($parts[$i]) ? (int) $parts[$i] : null;

        return [$time, $id(1), $id(2), count($parts) === 3];
    }

    /**
     * "time|lowest post id|lowest set id" at the last item's second. When
     * this page ended in the same second as the last one and showed no
     * posts (or sets) from it, the earlier id is kept, so nothing repeats.
     */
    private function nextCursor($items, ?Carbon $prevTime, ?int $prevPost, ?int $prevSet): string
    {
        $last   = $items->last()['created_at'];
        $atLast = $items->filter(fn ($it) => $it['created_at']->getTimestamp() === $last->getTimestamp());
        $same   = $prevTime && $prevTime->getTimestamp() === $last->getTimestamp();
        $minId  = fn (string $type, ?int $prev) => $atLast->where('type', $type)->map(fn ($it) => $this->itemId($it))->min()
            ?? ($same ? $prev : null);

        return $last->copy()->utc()->format('Y-m-d\\TH:i:s\\Z')
            . '|' . ($minId('post', $prevPost) ?? '')
            . '|' . ($minId('set', $prevSet) ?? '');
    }

}