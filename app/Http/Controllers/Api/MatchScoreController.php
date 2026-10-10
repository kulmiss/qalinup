<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MatchScore;
use App\Models\StudySet;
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

        // "New best" only when beating your own earlier time.
        $newBest = $score->exists && $time < $score->time_ms;

        if (!$score->exists || $time < $score->time_ms) {
            $score->time_ms = $time;
        }
        $score->plays = $score->exists ? $score->plays + 1 : 1;
        $score->save();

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
        $top = MatchScore::with('user:id,name,photo,premium_until')
            ->where('study_set_id', $set->id)
            ->orderBy('time_ms')
            ->orderBy('updated_at')
            ->limit(self::TOP)
            ->get();

        $rows = $top->values()->map(fn ($s, $i) => $this->row($s, $i + 1, $userId));

        $mine  = MatchScore::where('study_set_id', $set->id)->where('user_id', $userId)->first();
        $meRow = $rows->firstWhere('is_me', true);
        $myRank = $meRow['rank'] ?? null;

        if (!$meRow && $mine) {
            $myRank = MatchScore::where('study_set_id', $set->id)
                ->where('time_ms', '<', $mine->time_ms)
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