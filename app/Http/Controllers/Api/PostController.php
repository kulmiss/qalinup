<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Post;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class PostController extends Controller
{
    use ApiLogging;

    /** Author fields sent with every post. */
    private const AUTHOR = 'user:id,name,photo';

    /** Allowed visibility values — same set as study sets. */
    private const VISIBILITY = 'everyone,just_me,people_with_link';

    /**
     * Create a post (text, image, or both).
     * POST /api/v1/posts  — multipart/form-data: body?, image?, visible_to?
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'body'       => 'nullable|string|max:1000|required_without:image',
            'image'      => 'nullable|image|mimes:jpg,jpeg,png,webp|max:5120|required_without:body',
            'visible_to' => 'nullable|in:' . self::VISIBILITY,
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        $path = null;

        try {
            if ($request->hasFile('image')) {
                $path = $request->file('image')->store('posts', 'public');
            }

            $post = Post::create([
                'user_id'    => $request->user()->id,
                'body'       => $request->filled('body') ? trim($request->body) : null,
                'image_path' => $path,
                'visible_to' => $request->input('visible_to', 'everyone'),
            ]);

            $this->note($request, 'POST_STORE', 'Post created', [
                'post_id'    => $post->id,
                'has_image'  => $path !== null,
                'visible_to' => $post->visible_to,
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Post created successfully',
                'data'    => $post->load(self::AUTHOR),
            ], 201);
        } catch (\Throwable $e) {
            // Don't leave an orphaned image if the row failed to save.
            if ($path) {
                Storage::disk('public')->delete($path);
            }

            return $this->fail($request, 'POST_STORE', $e, [], 'Failed to create post');
        }
    }

    /**
     * List the authenticated user's posts, newest first.
     * GET /api/v1/posts?per_page=&visible_to=
     */
    public function index(Request $request)
    {
        try {
            $perPage = min((int) $request->query('per_page', 20), 50);

            // Optional filter; ignored if it isn't one of the allowed values.
            $visibleTo = $request->query('visible_to');
            $validFilter = in_array($visibleTo, explode(',', self::VISIBILITY), true);

            $posts = Post::query()
                ->where('user_id', $request->user()->id)
                ->when($validFilter, fn($q) => $q->where('visible_to', $visibleTo))
                ->with(self::AUTHOR)
                ->latest()
                ->paginate($perPage);

            return response()->json([
                'success' => true,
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

    /**
     * Update the user's own post.
     * POST /api/v1/posts/{id}  — multipart: body?, image?, remove_image?, visible_to?
     * (POST, not PUT: PHP doesn't parse multipart bodies on PUT.)
     */
    public function update(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'body'         => 'nullable|string|max:1000',
            'image'        => 'nullable|image|mimes:jpg,jpeg,png,webp|max:5120',
            'remove_image' => 'nullable|boolean',
            'visible_to'   => 'nullable|in:' . self::VISIBILITY,
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        // Owner-only: someone else's post looks like it doesn't exist.
        $post = Post::where('user_id', $request->user()->id)->find($id);
        if (!$post) {
            return response()->json(['success' => false, 'message' => 'Post not found'], 404);
        }

        $newPath = null;
        $oldPath = $post->image_path;

        try {
            if ($request->hasFile('image')) {
                $newPath = $request->file('image')->store('posts', 'public');
            }

            $body = $request->has('body')
                ? ($request->filled('body') ? trim($request->body) : null)
                : $post->body;

            $imagePath = $newPath
                ?? ($request->boolean('remove_image') ? null : $oldPath);

            if ($body === null && $imagePath === null) {
                if ($newPath) Storage::disk('public')->delete($newPath);
                return response()->json([
                    'success' => false,
                    'message' => 'A post needs text or an image.',
                ], 422);
            }

            $post->update([
                'body'       => $body,
                'image_path' => $imagePath,
                'visible_to' => $request->input('visible_to', $post->visible_to),
            ]);

            // Old file is only deleted once the row has saved.
            if ($oldPath && $oldPath !== $imagePath) {
                Storage::disk('public')->delete($oldPath);
            }

            $this->note($request, 'POST_UPDATE', 'Post updated', [
                'post_id'       => $post->id,
                'image_changed' => $oldPath !== $imagePath,
                'visible_to'    => $post->visible_to,
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Post updated successfully',
                'data'    => $post->load(self::AUTHOR),
            ]);
        } catch (\Throwable $e) {
            if ($newPath) {
                Storage::disk('public')->delete($newPath);
            }
            return $this->fail($request, 'POST_UPDATE', $e, [], 'Failed to update post');
        }
    }

    /**
     * Delete the user's own post (soft delete).
     * DELETE /api/v1/posts/{id}
     */
    public function destroy(Request $request, $id)
    {
        try {
            $post = Post::where('user_id', $request->user()->id)->find($id);
            if (!$post) {
                return response()->json(['success' => false, 'message' => 'Post not found'], 404);
            }

            $post->delete();

            $this->note($request, 'POST_DELETE', 'Post deleted', ['post_id' => $post->id]);

            return response()->json([
                'success' => true,
                'message' => 'Post deleted',
                'data'    => ['id' => $post->id],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'POST_DELETE', $e, [], 'Failed to delete post');
        }
    }
}
