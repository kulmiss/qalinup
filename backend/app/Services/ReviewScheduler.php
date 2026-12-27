<?php

namespace App\Services;

use App\Models\Flashcard;
use App\Models\FlashcardProgress;
use App\Models\StudySet;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;

/**
 * Smart review (spaced repetition): decides when a card comes back.
 *
 *   known, and due   -> 1 day, then 3 days, then interval × ease (max 365)
 *   known, not due   -> schedule unchanged (studying again early must not
 *                       push a card weeks away)
 *   missed           -> starts over, due right away, ease goes down
 */
class ReviewScheduler
{
    public const START_EASE = 2.5;
    public const MIN_EASE = 1.3;
    public const EASE_PENALTY = 0.2;
    public const MAX_INTERVAL_DAYS = 365;

    /** Sets the new schedule on the row (doesn't save it). */
    public static function apply(FlashcardProgress $row, bool $known, Carbon $at): void
    {
        $row->last_reviewed_at = $at;

        if (! $known) {
            $row->reps          = 0;
            $row->interval_days = 0;
            $row->ease          = max(self::MIN_EASE, round(($row->ease ?? self::START_EASE) - self::EASE_PENALTY, 2));
            $row->due_at        = $at;

            return;
        }

        if ($row->due_at && $row->due_at->gt($at)) {
            return; // known, but studied again before it was due
        }

        $reps = (int) $row->reps;
        $ease = $row->ease ?? self::START_EASE;
        $days = match (true) {
            $reps === 0 => 1,
            $reps === 1 => 3,
            // round(): 10 × 2.3 must not become 24 because of float dust.
            default => (int) ceil(round($row->interval_days * $ease, 4)),
        };

        $row->ease          = $ease;
        $row->interval_days = max(1, min($days, self::MAX_INTERVAL_DAYS));
        $row->reps          = $reps + 1;
        $row->due_at        = $at->copy()->addDays($row->interval_days);
    }

    /** This user's scheduled cards, only from sets they can still open. */
    public static function cardsOf(int $userId): Builder
    {
        return FlashcardProgress::query()
            ->where('flashcard_progress.user_id', $userId)
            ->whereIn('flashcard_progress.flashcard_id', Flashcard::query()
                ->select('flashcards.id')
                ->whereIn('flashcards.study_set_id', StudySet::openableBy($userId)->select('study_sets.id')));
    }

    /** How many cards wait for a review now. */
    public static function dueCount(int $userId): int
    {
        return self::cardsOf($userId)->where('flashcard_progress.due_at', '<=', now())->count();
    }
}
