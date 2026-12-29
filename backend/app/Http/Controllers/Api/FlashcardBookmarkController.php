<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Flashcard;
use App\Models\FlashcardBookmark;
use App\Models\StudySet;
use App\Support\ApiLogging;
use App\Support\Race;
use Illuminate\Http\Request;

class FlashcardBookmarkController extends Controller
{
    use ApiLogging;

    /** POST /api/v1/flashcards/{id}/bookmark — star (idempotent). */
    public function store(Request $request, $id)
    {
        return $this->set($request, (int) $id, true);
    }

    /** DELETE /api/v1/flashcards/{id}/bookmark — un-star (idempotent). */
    public function destroy(Request $request, $id)
    {
        return $this->set($request, (int) $id, false);
    }

    private function set(Request $request, int $id, bool $star)
    {
        try {
            $me = $request->user()->id;

            // Only cards in sets you can see.
            $visibleSets = StudySet::openableBy($me)->select('id');
            $card = Flashcard::whereIn('study_set_id', $visibleSets)->find($id);

            if (!$card) {
                return response()->json(['status' => false, 'message' => 'Card not found'], 404);
            }

            if ($star) {
                Race::run(fn () => FlashcardBookmark::firstOrCreate(['user_id' => $me, 'flashcard_id' => $card->id]));
            } else {
                FlashcardBookmark::where('user_id', $me)->where('flashcard_id', $card->id)->delete();
            }

            $this->debug($request, 'BOOKMARK', $star ? 'Card starred' : 'Card unstarred', [
                'flashcard_id' => $card->id,
            ]);

            return response()->json(['status' => true, 'data' => ['starred' => $star]]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'BOOKMARK', $e, [], 'Failed to update bookmark');
        }
    }
}