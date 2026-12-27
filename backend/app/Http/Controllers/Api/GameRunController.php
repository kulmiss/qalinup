<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GameRun;
use App\Models\StudySet;
use Illuminate\Http\Request;

class GameRunController extends Controller
{
    /**
     * POST study-sets/{studySet}/game-runs  { mode: match|speed, seconds? }
     *
     * The app calls this the moment a Match or Speed Round clock starts and
     * sends the returned "run" with the score. Without it, no score is saved.
     */
    public function store(Request $request, StudySet $studySet)
    {
        $userId = $request->user()->id;
        abort_unless($studySet->isOpenableBy($userId), 404);

        $data = $request->validate([
            'mode'    => 'required|in:match,speed',
            'seconds' => 'required_if:mode,speed|nullable|integer|in:30,60,90,120',
        ]);

        $run = GameRun::start(
            $userId,
            $studySet->id,
            $data['mode'],
            $data['mode'] === 'speed' ? (int) $data['seconds'] : null,
        );

        return response()->json(['status' => true, 'data' => ['run' => $run->token]], 201);
    }
}
