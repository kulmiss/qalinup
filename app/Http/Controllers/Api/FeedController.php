<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\FlashcardProgress;
use App\Models\Post;
use App\Models\SponsoredAd;
use App\Models\StudySet;
use App\Models\User;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Cache;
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
     */
    public function index(Request $request)
    {
        $validator = Validator::make($request->query(), [
            'type'   => 'nullable|in:all,posts,sets',
            'topic'  => 'nullable|string|max:60',
            'before' => 'nullable|date',
            'limit'  => 'nullable|integer|min:1|max:50',
        ]);
        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        try {
            $type   = $request->query('type', 'all');
            $topic  = $request->query('topic');
            $limit  = (int) $request->query('limit', 20);
            $before = $request->filled('before') ? Carbon::parse($request->query('before')) : null;
            $me     = $request->user()->id;

            // Same topic condition for posts and sets.
            $inTopic = fn($q) => $q->whereHas(
                'topics',
                fn($t) => $t->where('slug', $topic)->where('is_active', true)
            );

            // General feed: other people's content from visible authors.
            // Topic page: everything in the topic, including your own
            // (even if you're an admin — others still never see admins').
            $whose = fn($q) => $topic
                ? $q->where(fn($w) => $w->fromVisibleAuthors()->orWhere('user_id', $me))
                : $q->fromVisibleAuthors()->where('user_id', '!=', $me);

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
                ->when($before, fn($q) => $q->where('created_at', '<', $before))
                ->with(self::AUTHOR)
                ->latest()
                ->limit($limit)
                ->get()
                ->map(fn($p) => ['type' => 'post', 'created_at' => $p->created_at, 'post' => $p])
                : collect();

            $sets = $wantSets
                ? StudySet::query()
                ->tap($whose)
                ->where('visible_to', 'everyone')
                ->when($topic, $inTopic)
                ->when($before, fn($q) => $q->where('created_at', '<', $before))
                ->with(self::AUTHOR)
                ->withCount('flashcards')
                ->latest()
                ->limit($limit)
                ->get()
                ->map(fn($s) => ['type' => 'set', 'created_at' => $s->created_at, 'set' => $s])
                : collect();

            // Merge both streams, keep the newest $limit overall.
            $items = $posts->concat($sets)
                ->sortByDesc('created_at')
                ->take($limit)
                ->values();

            $nextBefore = $items->count() === $limit
                ? $items->last()['created_at']->toISOString()
                : null;

            $this->debug($request, 'FEED', 'Feed page served', [
                'type'  => $type,
                'topic' => $topic,
                'items' => $items->count(),
                'more'  => $nextBefore !== null,
            ]);

            return response()->json([
                'success' => true,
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
     * Home screen sections, in a stable order (no shuffling), so rows
     * only change when the underlying data changes. Sponsored ads are
     * the exception: the app mixes them into the feed itself.
     * GET /api/v1/home
     */
    public function home(Request $request)
    {
        try {
            $me = $request->user()->id;

            // Sets turned off: no set sections, only sponsored cards.
            if (!$this->setsEnabled()) {
                return response()->json([
                    'success' => true,
                    'data'    => [
                        'jump_back_in'    => [],
                        'others_studying' => [],
                        'popular_sets'    => [],
                        'creators'        => [],
                        'quick_quiz'      => null,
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
                ->where(fn($q) => $q->where('user_id', $me)->orWhere('visible_to', 'everyone'))
                ->whereHas('flashcards.progress', fn($p) => $p->where('user_id', $me))
                ->with(self::AUTHOR)
                ->withCount([
                    'flashcards',
                    'flashcards as mastered_count' => $byStatus('mastered'),
                    'flashcards as learning_count' => $byStatus('learning'),
                ])
                ->orderByDesc(
                    FlashcardProgress::select('flashcard_progress.updated_at')
                        ->join('flashcards', 'flashcards.id', '=', 'flashcard_progress.flashcard_id')
                        ->whereColumn('flashcards.study_set_id', 'study_sets.id')
                        ->where('flashcard_progress.user_id', $me)
                        ->latest('flashcard_progress.updated_at')
                        ->limit(1)
                )
                ->limit(6)
                ->get();

            // "What others are studying": most recently updated public sets
            // from other people. id breaks ties so the order never flips.
            $othersStudying = StudySet::fromVisibleAuthors()
                ->where('visible_to', 'everyone')
                ->where('user_id', '!=', $me)
                ->with(self::AUTHOR)
                ->withCount('flashcards')
                ->orderByDesc('updated_at')
                ->orderByDesc('id')
                ->limit(10)
                ->get();

            // "Popular flashcard sets": biggest public sets from others
            // (3+ cards), not already shown above.
            $popularSets = StudySet::fromVisibleAuthors()
                ->where('visible_to', 'everyone')
                ->where('user_id', '!=', $me)
                ->whereNotIn('id', $othersStudying->pluck('id'))
                ->with(self::AUTHOR)
                ->withCount('flashcards')
                ->having('flashcards_count', '>=', 3)
                ->orderByDesc('flashcards_count')
                ->orderByDesc('id')
                ->limit(10)
                ->get();

            // "Top creators": people with the most public sets. Same list
            // for everyone, so it's counted once every 10 minutes and
            // each user just drops themselves from it.
            $creators = Cache::remember('home:top_creators', 600, fn() => User::select('id', 'name', 'photo', 'premium_until')
                ->visibleToPublic()
                ->withCount(['studySets as sets_count' => fn($q) => $q->where('visible_to', 'everyone')])
                ->having('sets_count', '>', 0)
                ->orderByDesc('sets_count')
                ->orderBy('id')
                ->limit(11)
                ->get())
                ->where('id', '!=', $me)
                ->take(10)
                ->values();

            // "Quick quiz": 3 multiple-choice questions from one public set.
            $quickQuiz = $this->quickQuiz($me);

            // Sponsored cards: live ads only. A failure here must never
            // break the home screen, so it falls back to none.
            try {
                $sponsored = SponsoredAd::forHome();
            } catch (\Throwable $e) {
                $this->debug($request, 'HOME', 'Sponsored ads skipped', ['error' => $e->getMessage()]);
                $sponsored = collect();
            }

            $this->debug($request, 'HOME', 'Home sections served', [
                'jump_back_in'    => $jumpBackIn->count(),
                'others_studying' => $othersStudying->count(),
                'popular_sets'    => $popularSets->count(),
                'creators'        => $creators->count(),
                'quick_quiz'      => $quickQuiz ? $quickQuiz['set']->id : null,
                'sponsored'       => $sponsored->count(),
            ]);

            return response()->json([
                'success' => true,
                'data'    => [
                    'jump_back_in'    => $jumpBackIn,
                    'others_studying' => $othersStudying,
                    'popular_sets'    => $popularSets,
                    'creators'        => $creators,
                    'quick_quiz'      => $quickQuiz,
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

            // Hidden users (admins) don't exist to anyone but themselves.
            $user = User::select('id', 'name', 'photo', 'premium_until')
                ->when(!$isMe, fn($q) => $q->visibleToPublic())
                ->find($id);
            if (!$user) {
                return response()->json(['success' => false, 'message' => 'User not found'], 404);
            }

            return response()->json([
                'success' => true,
                'data'    => [
                    'id'          => $user->id,
                    'name'        => $user->name,
                    'photo'       => $user->photo,
                    'is_premium'  => $user->is_premium,
                    'is_me'       => $isMe,
                    'sets_count'  => $this->setsEnabled()
                        ? $this->visibleTo(StudySet::query(), $user->id, $isMe)->count()
                        : 0,
                    'posts_count' => $this->postsEnabled()
                        ? $this->visibleTo(Post::query(), $user->id, $isMe)->count()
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
            $isMe = $request->user()->id === (int) $id;

            if (!$this->setsEnabled()) {
                return response()->json(['success' => true, 'data' => []]);
            }

            $sets = $this->visibleTo(StudySet::query(), (int) $id, $isMe)
                ->with(self::AUTHOR)
                ->withCount('flashcards')
                ->latest()
                ->paginate(min((int) $request->query('per_page', 20), 50));

            return response()->json(['success' => true, 'data' => $sets->items()]);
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
            $me   = $request->user()->id;
            $isMe = $me === (int) $id;

            if (!$this->postsEnabled()) {
                return response()->json(['success' => true, 'data' => []]);
            }

            $posts = $this->visibleTo(Post::query(), (int) $id, $isMe)
                ->withLikeInfo($me)
                ->with(self::AUTHOR)
                ->latest()
                ->paginate(min((int) $request->query('per_page', 20), 50));

            return response()->json(['success' => true, 'data' => $posts->items()]);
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
    private function quickQuiz(int $me): ?array
    {
        $seed = crc32(now()->toDateString() . ':' . $me);

        // Public sets with 4+ cards (id => owner), counted once every
        // 10 minutes for everyone; then this user's own sets are dropped.
        $candidates = collect(Cache::remember('home:quiz_candidates', 600, fn() => StudySet::fromVisibleAuthors()
            ->where('visible_to', 'everyone')
            ->has('flashcards', '>=', 4)
            ->orderBy('id')
            ->pluck('user_id', 'id')
            ->all()))
            ->reject(fn($ownerId) => (int) $ownerId === $me)
            ->keys()
            ->values();

        if ($candidates->isEmpty()) {
            return null;
        }

        $set = StudySet::with(self::AUTHOR)
            ->withCount('flashcards')
            ->find($candidates[$seed % $candidates->count()]);

        // Deleted since the list was cached.
        if (!$set) {
            return null;
        }

        $cards = $set->flashcards()->get(['id', 'term', 'definition']);

        $questions = $cards->shuffle($seed)
            ->take(3)
            ->values()
            ->map(function ($card, $i) use ($cards, $seed) {
                $wrong = $cards->where('id', '!=', $card->id)
                    ->pluck('definition')
                    ->unique()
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
                    'answer_index' => $options->search($card->definition),
                ];
            });

        return ['set' => $set, 'questions' => $questions];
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
     * and nothing at all from hidden users (admins).
     */
    private function visibleTo($query, int $userId, bool $isMe)
    {
        return $query->where('user_id', $userId)
            ->when(!$isMe, fn($q) => $q->where('visible_to', 'everyone')->fromVisibleAuthors());
    }
}