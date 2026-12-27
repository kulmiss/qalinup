<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Flashcard;
use App\Models\FlashcardProgress;
use App\Models\StudySet;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class FlashcardProgressController extends Controller
{
    use ApiLogging;

    /**
     * Save a flashcards round.
     * POST /api/v1/flashcards/progress  {results: [{id, known}]}
     * known=true → mastered, false → learning (latest answer wins).
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'results'         => 'required|array|min:1|max:1000',
            'results.*.id'    => 'required|integer',
            'results.*.known' => 'required|boolean',
        ]);
        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Invalid progress'], 422);
        }

        try {
            $me      = $request->user()->id;
            $answers = collect($request->results)->keyBy('id'); // last one per card wins

            // Only cards in sets you can see.
            $visibleSets = StudySet::openableBy($me)->select('id');
            $cardIds = Flashcard::whereIn('id', $answers->keys())
                ->whereIn('study_set_id', $visibleSets)
                ->pluck('id');

            DB::transaction(function () use ($cardIds, $answers, $me) {
                foreach ($cardIds as $cardId) {
                    $known = (bool) $answers[$cardId]['known'];

                    $row = FlashcardProgress::firstOrNew([
                        'user_id'      => $me,
                        'flashcard_id' => $cardId,
                    ]);
                    $row->status       = $known ? 'mastered' : 'learning';
                    $row->times_known  = ($row->times_known ?? 0) + ($known ? 1 : 0);
                    $row->times_missed = ($row->times_missed ?? 0) + ($known ? 0 : 1);
                    $row->save();
                }
            });

            $this->debug($request, 'CARD_PROGRESS', 'Progress saved', [
                'cards' => $cardIds->count(),
            ]);

            return response()->json(['status' => true]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'CARD_PROGRESS', $e, [], 'Failed to save progress');
        }
    }

    /**
     * "Reset progress" for one set.
     * DELETE /api/v1/study-sets/{id}/progress
     */
    public function reset(Request $request, $id)
    {
        // Your own progress, so any set you have cards from may be reset
        // (even one that went private). It must exist, though.
        if (! ctype_digit((string) $id) || ! StudySet::withTrashed()->whereKey($id)->exists()) {
            return response()->json(['status' => false, 'message' => 'Study set not found'], 404);
        }

        try {
            $deleted = FlashcardProgress::where('user_id', $request->user()->id)
                ->whereIn('flashcard_id', Flashcard::where('study_set_id', $id)->select('id'))
                ->delete();

            // Remember the reset: study mode ✓ start over, and the set
            // stays in "Jump back in".
            DB::table('study_set_resets')->updateOrInsert(
                ['user_id' => $request->user()->id, 'study_set_id' => (int) $id],
                ['reset_at' => now()],
            );

            $this->debug($request, 'CARD_PROGRESS', 'Progress reset', [
                'study_set_id' => (int) $id,
                'cards'        => $deleted,
            ]);

            return response()->json(['status' => true]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'CARD_PROGRESS', $e, [], 'Failed to reset progress');
        }
    }
}