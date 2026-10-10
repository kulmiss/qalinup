<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MatchScore;
use App\Models\StudySet;
use App\Services\LeaderboardNotifier;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class MatchScoreController extends Controller
{
    private const TOP = 50;

    /** GET study-sets/{studySet}/match-scores */
    public function index(Request $request, StudySet $studySet)
    {
        $userId = $request->user()->id;
        $this->ensureVisible($studySet, $userId);

        return response()->json($this->board($studySet, $userId) + ['new_best' => false]);
    }

    /** POST study-sets/{studySet}/match-scores  { time_ms } */
    public function store(Request $request, StudySet $studySet)
    {
        $userId = $request->user()->id;
        $this->ensureVisible($studySet, $userId);

        // 6 pairs can't be done in under ~1.5s; blocks fake scores.
        $time = (int) $request->validate([
            'time_ms' => 'required|integer|min:1500|max:3600000',
        ])['time_ms'];

        $score = MatchScore::firstOrNew([
            'study_set_id' => $studySet->id,
            'user_id'      => $userId,
        ]);

        $oldMs = $score->exists ? $score->time_ms : null;

        // "New best" only when beating your own earlier time.
        $newBest  = $score->exists && $time < $score->time_ms;
        $improved = !$score->exists || $time < $score->time_ms;

        if ($improved) {
            $score->time_ms = $time;
        }
        $score->plays = $score->exists ? $score->plays + 1 : 1;

        // updated_at = when this best time was set (the tie-breaker:
        // first to reach a time ranks higher). A slower play only counts
        // the play, so it must not move you down among equal times.
        $score->timestamps = $improved;
        $score->save();
        $score->timestamps = true;

        // Tell the players you just passed (after the response is sent).
        if ($improved) {
            dispatch(fn () => app(LeaderboardNotifier::class)
                ->match($studySet, $userId, $oldMs, $time))->afterResponse();
        }

        Log::info('[MATCH] Score saved', [
            'set_id'   => $studySet->id,
            'user_id'  => $userId,
            'time_ms'  => $time,
            'best_ms'  => $score->time_ms,
            'new_best' => $newBest,
        ]);

        return response()->json($this->board($studySet, $userId) + ['new_best' => $newBest]);
    }

    /** Top 50, plus your own row if you're below them. */
    private function board(StudySet $set, int $userId): array
    {
        // One fixed order everywhere: fastest, then first to reach that
        // time, then id, so every rank is unique and never shuffles.
        $top = MatchScore::with('user:id,name,photo,premium_until')
            ->where('study_set_id', $set->id)
            ->orderBy('time_ms')
            ->orderBy('updated_at')
            ->orderBy('id')
            ->limit(self::TOP)
            ->get();

        $rows = $top->values()->map(fn ($s, $i) => $this->row($s, $i + 1, $userId));

        $mine  = MatchScore::where('study_set_id', $set->id)->where('user_id', $userId)->first();
        $meRow = $rows->firstWhere('is_me', true);
        $myRank = $meRow['rank'] ?? null;

        if (!$meRow && $mine) {
            // Everyone ahead of you in that same order.
            $myRank = MatchScore::where('study_set_id', $set->id)
                ->where(fn ($q) => $q
                    ->where('time_ms', '<', $mine->time_ms)
                    ->orWhere(fn ($t) => $t
                        ->where('time_ms', $mine->time_ms)
                        ->where(fn ($u) => $u
                            ->where('updated_at', '<', $mine->updated_at)
                            ->orWhere(fn ($v) => $v
                                ->where('updated_at', $mine->updated_at)
                                ->where('id', '<', $mine->id)))))
                ->count() + 1;
            $rows->push($this->row($mine->load('user:id,name,photo,premium_until'), $myRank, $userId));
        }

        return [
            'scores'     => $rows->values(),
            'my_rank'    => $myRank,
            'my_best_ms' => $mine?->time_ms,
            'total'      => MatchScore::where('study_set_id', $set->id)->count(),
        ];
    }

    private function row(MatchScore $s, int $rank, int $userId): array
    {
        return [
            'rank'    => $rank,
            'time_ms' => $s->time_ms,
            'is_me'   => $s->user_id === $userId,
            'user'    => [
                'id'    => $s->user->id,
                'name'  => $s->user->name,
                'photo' => $s->user->photo,
                'is_premium' => $s->user->is_premium,
            ],
        ];
    }

    /** "Only me" sets have no leaderboard for other people. */
    private function ensureVisible(StudySet $set, int $userId): void
    {
        abort_if($set->visible_to === 'just_me' && $set->user_id !== $userId, 404);
    }
}