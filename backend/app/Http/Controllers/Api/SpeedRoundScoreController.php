<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GameRun;
use App\Models\SpeedRoundScore;
use App\Models\StudySet;
use App\Services\LeaderboardNotifier;
use App\Support\Race;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

/**
 * Speed Round leaderboard: best score per player, per set, per round
 * length (a 30s round and a 2 min round aren't compared).
 * Highest score first; on a tie, whoever got it first ranks higher.
 */
class SpeedRoundScoreController extends Controller
{
    private const TOP = 50;
    private const LENGTHS = [30, 60, 90, 120];

    /** GET study-sets/{studySet}/speed-round-scores?seconds=60 */
    public function index(Request $request, StudySet $studySet)
    {
        $userId = $request->user()->id;
        $this->ensureVisible($studySet, $userId);

        $seconds = (int) $request->validate([
            'seconds' => 'required|integer|in:' . implode(',', self::LENGTHS),
        ])['seconds'];

        return response()->json(
            $this->board($studySet, $seconds, $userId) + ['new_best' => false]
        );
    }

    /** POST study-sets/{studySet}/speed-round-scores  { seconds, score, correct, wrong, best_streak, run } */
    public function store(Request $request, StudySet $studySet)
    {
        $userId = $request->user()->id;
        $this->ensureVisible($studySet, $userId);

        $data = $request->validate([
            'seconds'     => 'required|integer|in:' . implode(',', self::LENGTHS),
            'score'       => 'required|integer|min:1',
            'correct'     => 'required|integer|min:0|max:10000',
            'wrong'       => 'required|integer|min:0|max:10000',
            'best_streak' => 'required|integer|min:0|max:10000',
            'run'         => 'required|string|max:40',
        ], [
            '*.required' => 'Update the app to save your score.',
        ]);
        $seconds = (int) $data['seconds'];
        $points  = (int) $data['score'];

        // The round must have started on the server (POST game-runs) with
        // this length, and its clock and points must add up.
        $run = GameRun::forScore($data['run'], $userId, $studySet->id, 'speed');
        if (!$run || (int) $run->seconds !== $seconds) {
            return response()->json([
                'status'  => false,
                'message' => 'Update the app to save your score.',
            ], 422);
        }

        // Same run sent again (the answer was lost): just show the board.
        if ($run->used_at) {
            return response()->json($this->board($studySet, $seconds, $userId) + ['new_best' => false]);
        }

        $real = $run->speedScoreIsReal(
            $seconds,
            $points,
            (int) $data['correct'],
            (int) $data['wrong'],
            (int) $data['best_streak'],
        );

        // A copy of this request got here first: it saves the score.
        if (!$run->claim($points)) {
            return response()->json($this->board($studySet, $seconds, $userId) + ['new_best' => false]);
        }

        if (!$real) {
            Log::warning('[SPEED_ROUND] Score refused: does not add up', [
                'set_id'     => $studySet->id,
                'user_id'    => $userId,
                'seconds'    => $seconds,
                'score'      => $points,
                'correct'    => (int) $data['correct'],
                'wrong'      => (int) $data['wrong'],
                'streak'     => (int) $data['best_streak'],
                'elapsed_ms' => $run->elapsedMs(),
            ]);

            return response()->json(['status' => false, 'message' => 'Score not possible.'], 422);
        }

        [$score, $old, $improved] = Race::run(function () use ($studySet, $userId, $seconds, $points, $data) {
            $score = SpeedRoundScore::lockForUpdate()->firstOrNew([
                'study_set_id' => $studySet->id,
                'user_id'      => $userId,
                'seconds'      => $seconds,
            ]);

            $old = $score->exists ? $score->score : null;

            // New best: first score on this board, or beating your own.
            $improved = !$score->exists || $points > $score->score;

            if ($improved) {
                $score->score       = $points;
                $score->correct     = (int) ($data['correct'] ?? 0);
                $score->best_streak = (int) ($data['best_streak'] ?? 0);
            }
            $score->plays = $score->exists ? $score->plays + 1 : 1;

            // updated_at = when this best was set (the tie-breaker), so a
            // lower game only counts the play and never moves you down.
            $score->timestamps = $improved;
            $score->save();
            $score->timestamps = true;

            return [$score, $old, $improved];
        });

        // Tell the players you just passed (after the response is sent).
        if ($improved) {
            dispatch(fn () => app(LeaderboardNotifier::class)
                ->speedRound($studySet, $userId, $old, $points, $seconds))->afterResponse();
        }

        Log::info('[SPEED_ROUND] Score saved', [
            'set_id'   => $studySet->id,
            'user_id'  => $userId,
            'seconds'  => $seconds,
            'score'    => $points,
            'best'     => $score->score,
            'new_best' => $improved,
        ]);

        return response()->json(
            $this->board($studySet, $seconds, $userId) + ['new_best' => $improved]
        );
    }

    /** Top 50, plus your own row if you're below them. */
    private function board(StudySet $set, int $seconds, int $userId): array
    {
        $base = fn () => SpeedRoundScore::board($set->id, $userId)
            ->where('seconds', $seconds);

        // One fixed order: highest score, then first to reach it, then id.
        $top = $base()
            ->with('user:id,name,photo,premium_until')
            ->orderByDesc('score')
            ->orderBy('updated_at')
            ->orderBy('id')
            ->limit(self::TOP)
            ->get();

        $rows   = $top->values()->map(fn ($s, $i) => $this->row($s, $i + 1, $userId));
        $mine   = $base()->where('user_id', $userId)->first();
        $meRow  = $rows->firstWhere('is_me', true);
        $myRank = $meRow['rank'] ?? null;

        if (!$meRow && $mine) {
            // Everyone ahead of you in that same order.
            $myRank = $base()
                ->where(fn ($q) => $q
                    ->where('score', '>', $mine->score)
                    ->orWhere(fn ($t) => $t
                        ->where('score', $mine->score)
                        ->where(fn ($u) => $u
                            ->where('updated_at', '<', $mine->updated_at)
                            ->orWhere(fn ($v) => $v
                                ->where('updated_at', $mine->updated_at)
                                ->where('id', '<', $mine->id)))))
                ->count() + 1;

            $rows->push($this->row($mine->load('user:id,name,photo,premium_until'), $myRank, $userId));
        }

        return [
            'seconds'    => $seconds,
            'scores'     => $rows->values(),
            'my_rank'    => $myRank,
            'my_best'    => $mine?->score,
            'total'      => $base()->count(),
        ];
    }

    private function row(SpeedRoundScore $s, int $rank, int $userId): array
    {
        return [
            'rank'        => $rank,
            'score'       => $s->score,
            'correct'     => $s->correct,
            'best_streak' => $s->best_streak,
            'is_me'       => $s->user_id === $userId,
            'user'        => [
                'id'         => $s->user->id,
                'name'       => $s->user->name,
                'photo'      => $s->user->photo,
                'is_premium' => $s->user->is_premium,
            ],
        ];
    }

    /** "Only me" sets have no leaderboard for other people. */
    private function ensureVisible(StudySet $set, int $userId): void
    {
        abort_unless($set->isOpenableBy($userId), 404);
    }
}
