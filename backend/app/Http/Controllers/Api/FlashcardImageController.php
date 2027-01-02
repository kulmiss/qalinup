<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Support\ApiLogging;
use App\Support\PhotoPrivacy;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class FlashcardImageController extends Controller
{
    use ApiLogging;

    /**
     * Upload one flashcard image. The app sends the returned `path` as
     * flashcards[].image_path when it saves the set.
     * POST /api/v1/flashcards/images  multipart: image
     */
    public function store(Request $request)
    {
        // Images on cards are a Plus feature.
        if (!$request->user()->is_premium) {
            return response()->json([
                'status' => false,
                'premium_required' => true,
                'message' => __('Images on flashcards are a :app Plus feature.', ['app' => Config::appName()]),
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'image' => 'required|image|mimes:jpg,jpeg,png,webp,gif|max:5120',
        ], [
            'image.max' => 'Image must be 5 MB or smaller.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        try {
            $me = $request->user()->id;

            PhotoPrivacy::cleanFile($request->file('image')->getRealPath()); // no GPS place in public photos

            // Per-user folder: sets can only use images their owner uploaded.
            $path = $request->file('image')->store("flashcards/{$me}", 'public');

            $this->note($request, 'FLASHCARD_IMAGE', 'Card image uploaded', [
                'path' => $path,
            ]);

            /** @var \Illuminate\Filesystem\FilesystemAdapter $disk */
            $disk = Storage::disk('public');

            return response()->json([
                'status' => true,
                'data'    => [
                    'path' => $path,
                    'url'  => $disk->url($path),
                ],
            ], 201);
        } catch (\Throwable $e) {
            return $this->fail($request, 'FLASHCARD_IMAGE', $e, [], 'Failed to upload image');
        }
    }
}
