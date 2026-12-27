<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Services\ReviewScheduler;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class ReviewController extends Controller
{
    use ApiLogging;

    private const DEFAULT_LIMIT = 20;
    private const MAX_LIMIT = 50;

    /**
     * Cards that are due for review, from all your sets, most overdue first.
     * GET /api/v1/review?limit=20
     */
    public function index(Request $request)
    {
        try {
            $me    = $request->user()->id;
            $limit = filter_var($request->query('limit'), FILTER_VALIDATE_INT);
            $limit = $limit === false ? self::DEFAULT_LIMIT : max(1, min($limit, self::MAX_LIMIT));

            // Sets turned off in Nova: nothing to review.
            if (! Config::getBool('sets_enabled', true)) {
                return response()->json(['status' => true, 'data' => [
                    'due_count' => 0, 'next_due_at' => null, 'cards' => [],
                ]]);
            }

            $now   = now();
            $cards = ReviewScheduler::cardsOf($me)
                ->where('flashcard_progress.due_at', '<=', $now)
                ->join('flashcards', 'flashcards.id', '=', 'flashcard_progress.flashcard_id')
                ->join('study_sets', 'study_sets.id', '=', 'flashcards.study_set_id')
                ->orderBy('flashcard_progress.due_at')
                ->orderBy('flashcard_progress.id')
                ->limit($limit)
                ->toBase()
                ->get([
                    'flashcards.id', 'flashcards.term', 'flashcards.definition', 'flashcards.image_path',
                    'flashcards.position', 'flashcards.study_set_id', 'study_sets.title as set_title',
                ]);

            // Fewer than asked = that's all of them: no need to count again.
            $due = $cards->count() < $limit ? $cards->count() : ReviewScheduler::dueCount($me);

            $next = $due === 0
                ? ReviewScheduler::cardsOf($me)->where('flashcard_progress.due_at', '>', $now)->min('flashcard_progress.due_at')
                : null;

            $this->debug($request, 'REVIEW', 'Review cards served', ['due' => $due, 'cards' => $cards->count()]);

            return response()->json(['status' => true, 'data' => [
                'due_count'   => $due,
                'next_due_at' => $next ? Carbon::parse($next)->toIso8601ZuluString() : null,
                'cards'       => $cards,
            ]]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'REVIEW', $e, [], 'Failed to load review cards');
        }
    }
}
