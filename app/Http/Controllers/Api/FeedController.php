<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Post;
use App\Models\StudySet;
use App\Models\User;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Validator;

class FeedController extends Controller
{
    use ApiLogging;

    private const AUTHOR = 'user:id,name,photo';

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

            $posts = in_array($type, ['all', 'posts'])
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

            $sets = in_array($type, ['all', 'sets'])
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
     * Home screen sections, shuffled on every call.
     * GET /api/v1/home
     */
    public function home(Request $request)
    {
        try {
            $me = $request->user()->id;

            // Your own latest sets (always shown, even if you're an admin).
            $jumpBackIn = StudySet::where('user_id', $me)
                ->withCount('flashcards')
                ->latest('updated_at')
                ->limit(6)
                ->get();

            // "What others are studying": recently active public sets from
            // other people, shuffled so the row changes on every refresh.
            $othersStudying = StudySet::fromVisibleAuthors()
                ->where('visible_to', 'everyone')
                ->where('user_id', '!=', $me)
                ->with(self::AUTHOR)
                ->withCount('flashcards')
                ->latest('updated_at')
                ->limit(20)
                ->get()
                ->shuffle()
                ->take(10)
                ->values();

            // Good public sets from others: take the 30 biggest (3+ cards),
            // then shuffle, so it's quality but different each time.
            $popularSets = StudySet::fromVisibleAuthors()
                ->where('visible_to', 'everyone')
                ->where('user_id', '!=', $me)
                ->whereNotIn('id', $othersStudying->pluck('id'))
                ->with(self::AUTHOR)
                ->withCount('flashcards')
                ->having('flashcards_count', '>=', 3)
                ->orderByDesc('flashcards_count')
                ->limit(30)
                ->get()
                ->shuffle()
                ->take(10)
                ->values();

            // People with the most public sets, shuffled.
            $creators = User::select('id', 'name', 'photo')
                ->visibleToPublic()
                ->where('id', '!=', $me)
                ->withCount(['studySets as sets_count' => fn($q) => $q->where('visible_to', 'everyone')])
                ->having('sets_count', '>', 0)
                ->orderByDesc('sets_count')
                ->limit(20)
                ->get()
                ->shuffle()
                ->take(10)
                ->values();

            $this->debug($request, 'HOME', 'Home sections served', [
                'jump_back_in'    => $jumpBackIn->count(),
                'others_studying' => $othersStudying->count(),
                'popular_sets'    => $popularSets->count(),
                'creators'        => $creators->count(),
            ]);

            return response()->json([
                'success' => true,
                'data'    => [
                    'jump_back_in'    => $jumpBackIn,
                    'others_studying' => $othersStudying,
                    'popular_sets'    => $popularSets,
                    'creators'        => $creators,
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
            $user = User::select('id', 'name', 'photo')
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
                    'is_me'       => $isMe,
                    'sets_count'  => $this->visibleTo(StudySet::query(), $user->id, $isMe)->count(),
                    'posts_count' => $this->visibleTo(Post::query(), $user->id, $isMe)->count(),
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
     * Owner sees everything; everyone else sees only public items,
     * and nothing at all from hidden users (admins).
     */
    private function visibleTo($query, int $userId, bool $isMe)
    {
        return $query->where('user_id', $userId)
            ->when(!$isMe, fn($q) => $q->where('visible_to', 'everyone')->fromVisibleAuthors());
    }
}
