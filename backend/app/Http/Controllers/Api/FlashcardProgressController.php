<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Flashcard;
use App\Models\FlashcardProgress;
use App\Models\StudySet;
use App\Services\ReviewScheduler;
use App\Support\ApiLogging;
use App\Support\Race;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class FlashcardProgressController extends Controller
{
    use ApiLogging;

    /**
     * Save a flashcards round.
     * POST /api/v1/flashcards/progress  {results: [{id, known}], answered_at?}
     * known=true → mastered, false → learning (latest answer wins).
     * Also plans when each card comes back (see ReviewScheduler).
     *
     * answered_at: when the round was really played, for rounds saved
     * offline and sent later. Missing (older apps, online rounds) = now.
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'results'         => 'required|array|min:1|max:1000',
            'results.*.id'    => 'required|integer',
            'results.*.known' => 'required|boolean',
            'answered_at'     => 'nullable|string|max:40|date',
        ]);
        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Invalid progress'], 422);
        }

        try {
            $me      = $request->user()->id;
            $answers = collect($request->results)->keyBy('id'); // last one per card wins
            $sentAt  = $this->answeredAt($request->input('answered_at'));
            $at      = $sentAt ?? now()->startOfSecond();

            $cardIds = Race::run(function () use ($answers, $me, $sentAt, $at) {
                // Only cards in sets you can see.
                $visibleSets = StudySet::openableBy($me)->select('id');
                $cardIds = Flashcard::whereIn('id', $answers->keys())
                    ->whereIn('study_set_id', $visibleSets)
                    // A round from before you reset the set must not bring the
                    // old progress back.
                    ->when($sentAt, fn ($q) => $q->whereNotIn('study_set_id', DB::table('study_set_resets')
                        ->where('user_id', $me)
                        ->where('reset_at', '>=', $sentAt)
                        ->select('study_set_id')))
                    ->orderBy('id')  // always the same order: two rounds don't block each other
                    ->sharedLock()   // a card can't be deleted while we save its answer
                    ->pluck('id');

                foreach ($cardIds as $cardId) {
                    $known = (bool) $answers[$cardId]['known'];

                    $row = FlashcardProgress::firstOrNew([
                        'user_id'      => $me,
                        'flashcard_id' => $cardId,
                    ]);

                    // Sent later, but this card was answered again since (or
                    // this is the same round sent twice): newest answer wins.
                    if ($sentAt && $row->last_reviewed_at?->gte($sentAt)) {
                        continue;
                    }

                    ReviewScheduler::apply($row, $known, $at);
                    if ($sentAt) {
                        $row->updated_at = $sentAt; // "last studied" = the real time
                    }
                    $row->status       = $known ? 'mastered' : 'learning';
                    $row->times_known  = ($row->times_known ?? 0) + ($known ? 1 : 0);
                    $row->times_missed = ($row->times_missed ?? 0) + ($known ? 0 : 1);
                    $row->save();
                }

                return $cardIds;
            });

            $this->debug($request, 'CARD_PROGRESS', 'Progress saved', [
                'cards' => $cardIds->count(),
            ]);

            return response()->json(['status' => true]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'CARD_PROGRESS', $e, [], 'Failed to save progress');
        }
    }

    /** answered_at in server time: never in the future, at most 7 days ago. */
    private function answeredAt(?string $raw): ?Carbon
    {
        if (blank($raw)) {
            return null;
        }

        return Carbon::parse($raw)
            ->setTimezone(config('app.timezone'))
            ->max(now()->subDays(7))
            ->min(now())
            ->startOfSecond();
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
            $me = $request->user()->id;
            $deleted = Race::run(function () use ($me, $id) {
                $deleted = FlashcardProgress::where('user_id', $me)
                    ->whereIn('flashcard_id', Flashcard::where('study_set_id', $id)->select('id'))
                    ->delete();

                // Remember the reset: study mode ✓ start over, and the set
                // stays in "Jump back in".
                DB::table('study_set_resets')->updateOrInsert(
                    ['user_id' => $me, 'study_set_id' => (int) $id],
                    ['reset_at' => now()],
                );

                return $deleted;
            });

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