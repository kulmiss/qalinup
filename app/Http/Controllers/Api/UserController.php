<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Flashcard;
use App\Models\Post;
use App\Models\PostImage;
use App\Models\StudySet;
use App\Services\SubscriptionService;
use Illuminate\Http\Request;
use App\Http\Controllers\Api\OnboardingController;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    public function __construct(private SubscriptionService $subscriptions) {}

    public function me(Request $request)
    {
        $user = $request->user();

        return response()->json([
            'status' => true,
            'message' => 'User profile fetched successfully',
            'data' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'uid' => $user->uid,
                'photo' => $user->photo,
                'phone' => $user->phone,
                'description' => $user->description,
                'status' => $user->status,
                'created_at' => $user->created_at,
                'can_change_name' => $user->canChangeName(),
                'subscription' => $this->subscriptions->status($user),
                'onboarding' => OnboardingController::payload($user),
            ],
        ]);
    }

    /**
     * DELETE /user — deletes the account and everything in it, for good.
     *
     * The database removes the rest through its foreign keys: sets, cards,
     * posts, likes, progress, scores, achievements, notifications, devices,
     * topics picked, searches. Uploaded pictures are removed from disk after.
     */
    public function destroy(Request $request)
    {
        $user = $request->user();
        $id   = $user->id;

        // Pictures to remove once the rows are gone (deleted ones too).
        $postIds = Post::withTrashed()->where('user_id', $id)->pluck('id');
        $setIds  = StudySet::withTrashed()->where('user_id', $id)->pluck('id');
        $files = collect()
            ->merge(PostImage::whereIn('post_id', $postIds)->pluck('path'))
            ->merge(Post::withTrashed()->whereIn('id', $postIds)->pluck('image_path'))
            ->merge(Flashcard::whereIn('study_set_id', $setIds)->pluck('image_path'))
            ->push($user->photo)
            // Full URLs (Google / DiceBear photos) aren't our files.
            ->filter(fn($p) => $p && !str_starts_with($p, 'http'))
            ->unique()
            ->values();

        try {
            DB::transaction(function () use ($user, $id, $postIds, $setIds) {
                // Reports about this user's posts and sets.
                DB::table('reports')
                    ->where(fn($q) => $q
                        ->where(fn($w) => $w->where('reportable_type', (new Post)->getMorphClass())->whereIn('reportable_id', $postIds))
                        ->orWhere(fn($w) => $w->where('reportable_type', (new StudySet)->getMorphClass())->whereIn('reportable_id', $setIds)))
                    ->delete();

                // Subscriptions point at payments, so they go first.
                DB::table('subscriptions')->where('user_id', $id)->delete();
                DB::table('payments')->where('user_id', $id)->delete();

                $user->tokens()->delete(); // signed out on every phone
                $user->delete();           // everything else follows
            });
        } catch (\Throwable $e) {
            Log::error('[ACCOUNT] Delete failed', ['user_id' => $id, 'error' => $e->getMessage()]);

            return response()->json([
                'status'  => false,
                'message' => "Couldn't delete your account. Please try again.",
            ], 500);
        }

        // Files: never let a missing file fail the request.
        rescue(fn() => Storage::disk('public')->delete($files->all()), null, false);

        // Cached share pictures of the profile, posts and sets.
        $og = array_merge(
            glob(storage_path("app/og/user-{$id}-*.jpg")) ?: [],
            ...$postIds->map(fn($p) => glob(storage_path("app/og/post-{$p}-*.jpg")) ?: [])->all(),
            ...$setIds->map(fn($s) => glob(storage_path("app/og/set-{$s}-*.jpg")) ?: [])->all(),
        );
        foreach ($og as $file) {
            @unlink($file);
        }

        Log::info('[ACCOUNT] Deleted', [
            'user_id' => $id,
            'posts'   => $postIds->count(),
            'sets'    => $setIds->count(),
            'files'   => $files->count(),
        ]);

        return response()->json([
            'status'  => true,
            'message' => 'Your account has been deleted.',
        ]);
    }

    // POST /user/name  { name }   (only once)
    public function updateName(Request $request)
    {
        $user = $request->user();

        if (! $user->canChangeName()) {
            return response()->json([
                'status' => false,
                'message' => "You've already changed your name once. It can't be changed again.",
            ]);
        }

        // Trim and collapse double spaces.
        $name = trim(preg_replace('/\s+/', ' ', (string) $request->input('name')));

        $validator = validator(['name' => $name], [
            'name' => ['required', 'string', 'min:2', 'max:40', "regex:/^[\pL\s'.-]+$/u"],
        ], [
            'name.required' => 'Enter your name.',
            'name.min' => 'Your name is too short.',
            'name.max' => 'Your name is too long (40 characters max).',
            'name.regex' => 'Use letters only.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
            ]);
        }

        if ($name === $user->name) {
            return response()->json([
                'status' => false,
                'message' => 'This is already your name.',
            ]);
        }

        $user->forceFill([
            'name' => $name,
            'name_changed_at' => now(),
        ])->save();

        return response()->json([
            'status' => true,
            'message' => 'Name updated',
            'data' => [
                'name' => $user->name,
                'can_change_name' => false,
            ],
        ]);
    }

    /** DiceBear styles the app offers. */
    private const AVATAR_STYLES = [
        'adventurer', 'adventurer-neutral', 'avataaars', 'big-smile', 'bottts',
        'fun-emoji', 'lorelei', 'micah', 'miniavs', 'notionists', 'open-peeps',
        'personas', 'pixel-art', 'thumbs',
    ];

    // POST /user/avatar  { style, seed }  — DiceBear avatar, built server-side
    public function updateAvatar(Request $request)
    {
        $validator = validator($request->all(), [
            'style' => ['required', Rule::in(self::AVATAR_STYLES)],
            'seed'  => ['required', 'string', 'max:40', 'regex:/^[A-Za-z0-9_-]+$/'],
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Pick an avatar from the list.',
            ]);
        }

        $user = $request->user();
        $user->forceFill([
            'photo' => "https://api.dicebear.com/9.x/{$request->style}/png?seed={$request->seed}&size=256",
        ])->save();

        return response()->json([
            'status' => true,
            'message' => 'Profile picture updated',
            'data' => ['photo' => $user->photo],
        ]);
    }

    // POST /user/phone  { phone }   (only once; can't be changed after)
    public function updatePhone(Request $request)
    {
        $user = $request->user();

        // Already set: locked forever.
        if ($user->phone) {
            if ($request->phone === $user->phone) {
                return response()->json([
                    'status' => true,
                    'message' => 'Phone number saved',
                    'data' => ['phone' => $user->phone],
                ]);
            }

            return response()->json([
                'status' => false,
                'message' => "Your account is already linked to a phone number. It can't be changed.",
            ]);
        }

        $validator = validator($request->all(), [
            'phone' => [
                'required',
                'regex:/^[679]\d{8}$/', // 615123456
                Rule::unique('users', 'phone'),
            ],
        ], [
            'phone.required' => 'Enter your phone number.',
            'phone.regex' => 'Enter a valid number, e.g. 61xxxxxxx.',
            'phone.unique' => 'This phone number is already used by another account.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
            ]);
        }

        $user->forceFill(['phone' => $request->phone])->save();

        return response()->json([
            'status' => true,
            'message' => 'Phone number saved',
            'data' => ['phone' => $user->phone],
        ]);
    }
}
