<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\Post;
use App\Models\StudySet;
use App\Models\User;
use App\Models\UserBlock;
use App\Services\InterestService;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class SearchController extends Controller
{
    use ApiLogging;

    private const AUTHOR = 'user:id,name,photo,premium_until';

    /**
     * Search sets, posts and people in one call.
     * GET /api/v1/search?q=&type=all|sets|posts|users&limit=
     *
     * Everyone's PUBLIC items are searchable, plus the user's own items
     * of any visibility. "Anyone with link" / "Only me" items of other
     * users never show up.
     */
    public function index(Request $request)
    {
        $validator = Validator::make($request->query(), [
            'q'     => 'required|string|max:100',
            'type'  => 'nullable|in:all,sets,posts,users',
            'limit' => 'nullable|integer|min:1|max:50',
        ]);
        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        try {
            $q     = trim($request->query('q'));
            $type  = $request->query('type', 'all');
            $limit = (int) $request->query('limit', 20);
            $me    = $request->user()->id;

            // What you search for shapes your Discover feed.
            InterestService::logSearch($me, $q);

            // Escape LIKE wildcards so "%" or "_" in a search are literal.
            $like = '%' . addcslashes($q, '%_\\') . '%';

            // Public from visible (non-admin) authors, or anything of your own.
            // People who blocked each other never find each other.
            $visible = fn ($query) => $query->notBlockedFor($me)->where(
                fn ($w) => $w->where(fn ($p) => $p->where('visible_to', 'everyone')->fromVisibleAuthors())
                    ->orWhere('user_id', $me)
            );

            // Sets turned off in configs (sets_enabled = 0): none.
            $sets = in_array($type, ['all', 'sets']) && Config::getBool('sets_enabled', true)
                ? $visible(StudySet::query())
                    ->where(fn ($w) => $w->where('title', 'like', $like)
                        ->orWhere('description', 'like', $like))
                    ->with(self::AUTHOR)
                    ->withCount('flashcards')
                    ->latest()
                    ->limit($limit)
                    ->get()
                : collect();

            // Posts turned off in configs (posts_enabled = 0): none.
            $posts = in_array($type, ['all', 'posts']) && Config::getBool('posts_enabled', true)
                ? $visible(Post::query())
                    ->where('body', 'like', $like)
                    ->with(self::AUTHOR)
                    ->withLikeInfo($me)
                    ->latest()
                    ->limit($limit)
                    ->get()
                : collect();

            $users = in_array($type, ['all', 'users'])
                ? User::select('id', 'name', 'photo', 'premium_until')
                    ->visibleToPublic()
                    ->tap(fn ($u) => UserBlock::hide($u, 'users.id', $me))
                    ->where('name', 'like', $like)
                    ->orderBy('name')
                    ->limit($limit)
                    ->get()
                : collect();

            $this->debug($request, 'SEARCH', 'Search served', [
                'type'  => $type,
                'sets'  => $sets->count(),
                'posts' => $posts->count(),
                'users' => $users->count(),
            ]);

            return response()->json([
                'status' => true,
                'data'    => [
                    'sets'  => $sets,
                    'posts' => $posts,
                    'users' => $users,
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'SEARCH', $e, [], 'Search failed');
        }
    }
}