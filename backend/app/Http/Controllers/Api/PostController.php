<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Post;
use App\Models\PostImage;
use App\Models\PostLike;
use App\Models\UserNotification;
use App\Services\AchievementService;
use App\Services\PushService;
use App\Support\UserLocale;
use App\Support\ApiLogging;
use App\Support\MaxLetters;
use App\Support\PhotoPrivacy;
use App\Support\ResolvesAppConfig;
use App\Support\ResolvesTopics;
use App\Support\Race;
use Illuminate\Contracts\Cache\LockTimeoutException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;

class PostController extends Controller
{
    // ResolvesTopics gives: maxTopics(), topicLength(), topicRules(),
    // resolveTopics() — shared with StudySetController.
    use ApiLogging, ResolvesAppConfig, ResolvesTopics;

    /** Author fields sent with every post. */
    private const AUTHOR = 'user:id,name,photo,premium_until';

    /** Allowed visibility values — same set as study sets. */
    private const VISIBILITY = 'everyone,just_me,people_with_link';

    private const IMAGE_RULE = 'image|mimes:jpg,jpeg,png,webp|max:5120';

    // configs key for the photo limit, and its fallback
    private const MAX_IMAGES_KEY     = 'post_max_images';
    private const DEFAULT_MAX_IMAGES = 4;

    // ---------------- Limits ----------------

    private function maxImages(): int
    {
        return max(1, $this->configInt(self::MAX_IMAGES_KEY, self::DEFAULT_MAX_IMAGES));
    }

    // ---------------- Helpers ----------------

    /** Store uploaded files; returns their paths in order. */
    private function storeImages(array $files): array
    {
        $paths = [];
        foreach ($files as $file) {
            PhotoPrivacy::cleanFile($file->getRealPath()); // no GPS place in public photos
            $paths[] = $file->store('posts', 'public');
        }
        return $paths;
    }

    private function deleteFiles(array $paths): void
    {
        if ($paths) {
            Storage::disk('public')->delete($paths);
        }
    }

    private function fullPost(Post $post, int $viewerId): Post
    {
        return Post::withLikeInfo($viewerId)
            ->with(self::AUTHOR)
            ->find($post->id);
    }

    /** Unlock achievements after the response is sent (never slows the request). */
    private function checkAchievements(int $userId, array $metrics): void
    {
        dispatch(fn () => app(AchievementService::class)->check($userId, $metrics))
            ->afterResponse();
    }

    // ---------------- Create ----------------

    /**
     * Create a post (text, photos, or both).
     * POST /api/v1/posts — multipart: body?, images[]?, topics[]?, visible_to?, client_id?
     *
     * client_id: the app's own id (uuid) for this post. When the answer got
     * lost and the app sends it again, it gets the post that was saved.
     */
    public function store(Request $request)
    {
        $maxImages = $this->maxImages();
        [$topicRules, $topicMessages] = $this->topicRules();

        $validator = Validator::make($request->all(), [
            'body'       => ['nullable', 'string', new MaxLetters(1000)],
            'images'     => "nullable|array|max:{$maxImages}",
            'images.*'   => self::IMAGE_RULE,
            'visible_to' => 'nullable|in:' . self::VISIBILITY,
            'client_id'  => 'bail|nullable|string|uuid',
        ] + $topicRules, [
            'images.max' => __('You can add up to :count photos.', ['count' => $maxImages]),
        ] + $topicMessages);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $files = $request->file('images', []);
        if (!$request->filled('body') && count($files) === 0) {
            return response()->json([
                'status' => false,
                'message' => 'A post needs text or at least one photo.',
            ], 422);
        }

        $me = $request->user()->id;

        $topicIds = $this->resolveTopics($request->input('topics', []), $me);
        if (is_string($topicIds)) {
            return response()->json(['status' => false, 'message' => $topicIds], 422);
        }

        if (! $request->filled('client_id')) {
            return $this->createPost($request, $me, $files, $topicIds);
        }

        $key = "post-sent:{$me}:" . strtolower($request->input('client_id'));

        try {
            return Cache::lock("{$key}:lock", 90)->block(20, function () use ($request, $me, $files, $topicIds, $key) {
                $saved = Post::where('user_id', $me)->find(Cache::get($key));

                return $saved
                    ? $this->created($saved, $me)
                    : $this->createPost($request, $me, $files, $topicIds, $key);
            });
        } catch (LockTimeoutException) {
            return response()->json([
                'status'  => false,
                'message' => 'Your post is still being saved. Please wait a moment.',
            ], 429);
        }
    }

    /** $sentKey: where to remember the new post, for when it's sent again. */
    private function createPost(Request $request, int $me, array $files, array $topicIds, ?string $sentKey = null): JsonResponse
    {
        $paths = [];

        try {
            $paths = $this->storeImages($files);

            $post = Race::run(function () use ($request, $me, $paths, $topicIds) {
                $post = Post::create([
                    'user_id'    => $me,
                    'body'       => $request->filled('body') ? trim($request->body) : null,
                    'image_path' => $paths[0] ?? null, // mirror of the first photo
                    'visible_to' => $request->input('visible_to') ?? 'everyone',
                ]);

                foreach ($paths as $pos => $path) {
                    PostImage::create([
                        'post_id'  => $post->id,
                        'path'     => $path,
                        'position' => $pos,
                    ]);
                }

                $post->topics()->sync($topicIds);

                return $post;
            });

            $this->note($request, 'POST_STORE', 'Post created', [
                'post_id'    => $post->id,
                'images'     => count($paths),
                'topics'     => count($topicIds),
                'visible_to' => $post->visible_to,
            ]);

            $this->checkAchievements($me, ['posts_created', 'photos_posted', 'topics_used']);

            if ($sentKey) {
                rescue(fn () => Cache::put($sentKey, $post->id, now()->addDay()));
            }

            return $this->created($post, $me);
        } catch (\Throwable $e) {
            // Don't leave orphaned files if the rows failed to save.
            $this->deleteFiles($paths);

            return $this->fail($request, 'POST_STORE', $e, [], 'Failed to create post');
        }
    }

    private function created(Post $post, int $me): JsonResponse
    {
        return response()->json([
            'status'  => true,
            'message' => 'Post created successfully',
            'data'    => $this->fullPost($post, $me),
        ], 201);
    }

    // ---------------- Update ----------------

    /**
     * Update the user's own post.
     * POST /api/v1/posts/{id} — multipart:
     *   body?, visible_to?,
     *   images[]? (new photos, appended),
     *   keep_images_sent=1 + keep_image_ids[] (existing photos to keep, in order),
     *   topics_sent=1 + topics[] (the full new topic list)
     */
    public function update(Request $request, $id)
    {
        $maxImages = $this->maxImages();
        [$topicRules, $topicMessages] = $this->topicRules();

        $validator = Validator::make($request->all(), [
            'body'             => ['nullable', 'string', new MaxLetters(1000)],
            'images'           => "nullable|array|max:{$maxImages}",
            'images.*'         => self::IMAGE_RULE,
            'keep_image_ids'   => 'nullable|array',
            'keep_image_ids.*' => 'integer',
            'visible_to'       => 'nullable|in:' . self::VISIBILITY,
        ] + $topicRules, $topicMessages);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $me = $request->user()->id;

        // Owner-only: someone else's post looks like it doesn't exist.
        $post = Post::where('user_id', $me)->find($id);
        if (!$post) {
            return response()->json(['status' => false, 'message' => 'Post not found'], 404);
        }

        $topicIds = null; // null = leave topics as they are
        if ($request->boolean('topics_sent')) {
            $topicIds = $this->resolveTopics($request->input('topics', []), $me);
            if (is_string($topicIds)) {
                return response()->json(['status' => false, 'message' => $topicIds], 422);
            }
        }

        $existing = $post->images; // ordered
        $files    = $request->file('images', []);

        // Which existing photos stay, in the order the app sent them.
        // Without keep_images_sent, all existing photos are kept.
        if ($request->boolean('keep_images_sent')) {
            $keep = collect($request->input('keep_image_ids', []))
                ->map(fn ($v) => $existing->firstWhere('id', (int) $v))
                ->filter()
                ->values();
        } else {
            $keep = $existing->values();
        }

        if ($keep->count() + count($files) > $maxImages) {
            return response()->json([
                'status' => false,
                'message' => __('You can add up to :count photos.', ['count' => $maxImages]),
            ], 422);
        }

        $body = $request->has('body')
            ? ($request->filled('body') ? trim($request->body) : null)
            : $post->body;

        if ($body === null && $keep->isEmpty() && count($files) === 0) {
            return response()->json([
                'status' => false,
                'message' => 'A post needs text or at least one photo.',
            ], 422);
        }

        $newPaths = [];

        try {
            $newPaths = $this->storeImages($files);
            $dropped  = $existing->whereNotIn('id', $keep->pluck('id'));

            Race::run(function () use ($post, $request, $body, $keep, $newPaths, $dropped, $topicIds) {
                // As saved now, also when this runs a second time.
                $post->refresh();
                $keep->each->refresh();

                // Removed photos.
                PostImage::whereIn('id', $dropped->pluck('id'))->delete();

                // Kept photos, in their new order.
                foreach ($keep as $pos => $img) {
                    $img->update(['position' => $pos]);
                }

                // New photos, after the kept ones.
                $start = $keep->count();
                foreach ($newPaths as $n => $path) {
                    PostImage::create([
                        'post_id'  => $post->id,
                        'path'     => $path,
                        'position' => $start + $n,
                    ]);
                }

                $post->update([
                    'body'       => $body,
                    'image_path' => $keep->first()?->path ?? ($newPaths[0] ?? null),
                    'visible_to' => $request->input('visible_to') ?? $post->visible_to,
                ]);

                if ($topicIds !== null) {
                    $post->topics()->sync($topicIds);
                }
            });

            // Only delete old files once the rows are safely saved.
            $this->deleteFiles($dropped->pluck('path')->all());

            $this->note($request, 'POST_UPDATE', 'Post updated', [
                'post_id'    => $post->id,
                'kept'       => $keep->count(),
                'added'      => count($newPaths),
                'removed'    => $dropped->count(),
                'topics'     => $topicIds === null ? 'unchanged' : count($topicIds),
                'visible_to' => $post->visible_to,
            ]);

            $this->checkAchievements($me, ['photos_posted', 'topics_used']);

            return response()->json([
                'status' => true,
                'message' => 'Post updated successfully',
                'data'    => $this->fullPost($post, $me),
            ]);
        } catch (\Throwable $e) {
            $this->deleteFiles($newPaths);

            return $this->fail($request, 'POST_UPDATE', $e, [], 'Failed to update post');
        }
    }

    // ---------------- My posts ----------------

    /**
     * List the authenticated user's posts, newest first.
     * GET /api/v1/posts?per_page=&visible_to=
     */
    public function index(Request $request)
    {
        try {
            $me      = $request->user()->id;
            $perPage = max(1, min((int) $request->query('per_page', 20), 50));

            // Optional filter; ignored if it isn't one of the allowed values.
            $visibleTo   = $request->query('visible_to');
            $validFilter = in_array($visibleTo, explode(',', self::VISIBILITY), true);

            $posts = Post::query()
                ->where('user_id', $me)
                ->when($validFilter, fn ($q) => $q->where('visible_to', $visibleTo))
                ->withLikeInfo($me)
                ->with(self::AUTHOR)
                ->latest()
                ->orderByDesc('id') // same-second items: stable pages
                ->paginate($perPage);

            return response()->json([
                'status' => true,
                'data'    => $posts->items(),
                'meta'    => [
                    'current_page' => $posts->currentPage(),
                    'last_page'    => $posts->lastPage(),
                    'per_page'     => $posts->perPage(),
                    'total'        => $posts->total(),
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'POST_INDEX', $e, [], 'Failed to load posts');
        }
    }

    // ---------------- Delete ----------------

    /**
     * Delete the user's own post (soft delete — files are kept so a
     * moderator/restore can bring it back).
     * DELETE /api/v1/posts/{id}
     */
    public function destroy(Request $request, $id)
    {
        try {
            $post = Post::where('user_id', $request->user()->id)->find($id);
            if (!$post) {
                return response()->json(['status' => false, 'message' => 'Post not found'], 404);
            }

            $post->delete();

            $this->note($request, 'POST_DELETE', 'Post deleted', ['post_id' => $post->id]);

            return response()->json([
                'status' => true,
                'message' => 'Post deleted',
                'data'    => ['id' => $post->id],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'POST_DELETE', $e, [], 'Failed to delete post');
        }
    }

    // ---------------- Likes ----------------

    /** POST /api/v1/posts/{id}/like — idempotent. */
    public function like(Request $request, $id)
    {
        return $this->setLike($request, $id, true);
    }

    /** DELETE /api/v1/posts/{id}/like — idempotent. */
    public function unlike(Request $request, $id)
    {
        return $this->setLike($request, $id, false);
    }

    private function setLike(Request $request, $id, bool $like)
    {
        try {
            $me = $request->user()->id;

            // You can like anything you can open: public posts, link-only
            // ones you opened with the link, or your own. Hidden authors'
            // posts don't exist.
            $post = Post::openableBy($me)
                ->where(fn ($q) => $q->fromVisibleAuthors()->orWhere('user_id', $me))
                ->find($id);

            if (!$post) {
                return response()->json(['status' => false, 'message' => 'Post not found'], 404);
            }

            if ($like) {
                $row = Race::run(fn () => PostLike::firstOrCreate(['post_id' => $post->id, 'user_id' => $me]));

                // Only a brand-new like on someone else's post notifies
                // and counts toward achievements.
                if ($row->wasRecentlyCreated && $post->user_id !== $me) {
                    $this->notifyLike($post, $request->user());
                    $this->checkAchievements($me, ['likes_given']);
                    $this->checkAchievements($post->user_id, ['likes_received']);
                }
            } else {
                PostLike::where('post_id', $post->id)->where('user_id', $me)->delete();

                // Unliked before they saw it: take the notification back.
                UserNotification::where([
                    'user_id'  => $post->user_id,
                    'actor_id' => $me,
                    'type'     => 'post_like',
                    'post_id'  => $post->id,
                ])->whereNull('read_at')->delete();
            }

            $this->debug($request, 'POST_LIKE', $like ? 'Post liked' : 'Post unliked', [
                'post_id' => $post->id,
            ]);

            return response()->json([
                'status' => true,
                'data'    => [
                    'liked'       => $like,
                    'likes_count' => $post->likes()->count(),
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'POST_LIKE', $e, [], 'Failed to update like');
        }
    }

    /**
     * In-app notification + push to the post's author.
     * Like → unlike → like again won't push twice (within a day).
     */
    private function notifyLike(Post $post, $liker): void
    {
        $notification = Race::run(fn () => UserNotification::firstOrCreate([
            'user_id'  => $post->user_id,
            'actor_id' => $liker->id,
            'type'     => 'post_like',
            'post_id'  => $post->id,
        ]));

        if (!$notification->wasRecentlyCreated) {
            return; // they already know
        }
        // Unliking took an unread one back; liking again puts it in the list
        // again, but the phone rings once.
        if (!Cache::add("like-push:{$post->id}:{$liker->id}", 1, now()->addDay())) {
            return;
        }

        // After the response is sent, so liking stays instant.
        // In the post author's app language (not the liker's).
        dispatch(fn () => UserLocale::run($post->user_id, fn () => app(PushService::class)->toUser(
            $post->user_id,
            __('push.like_title', ['name' => $liker->name]),
            $post->body ? Str::limit($post->body, 60) : __('push.like_photo'),
            ['type' => 'post_like', 'post_id' => $post->id],
        )))->afterResponse();
    }

    /**
     * One post — for notifications and push taps.
     * GET /api/v1/posts/{id}
     */
    public function show(Request $request, $id)
    {
        try {
            $me = $request->user()->id;

            // {id} is the post id, or the share code from a link (/p/aB3xK9pQ2m).
            $byLink = !ctype_digit((string) $id);

            $query = Post::where(fn ($q) => $q->fromVisibleAuthors()->orWhere('user_id', $me))
                ->withLikeInfo($me)
                ->with(self::AUTHOR);

            $post = $byLink
                ? $query->openableByCode((string) $id, $me)->first()
                : $query->openableBy($me)->find($id);

            if (!$post) {
                return response()->json(['status' => false, 'message' => 'Post not found'], 404);
            }

            // Opened with the link: it stays openable for this user.
            if ($byLink) {
                $post->rememberLinkAccess($me);
            }

            return response()->json(['status' => true, 'data' => $post]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'POST_SHOW', $e, [], 'Failed to load post');
        }
    }
}
