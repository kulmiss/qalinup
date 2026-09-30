<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\AchievementService;
use App\Support\ApiLogging;
use Illuminate\Http\Request;

class AchievementController extends Controller
{
    use ApiLogging;

    /** GET /api/v1/achievements — all badges with my progress. */
    public function index(Request $request, AchievementService $achievements)
    {
        try {
            $me = $request->user()->id;

            // Catch up on anything already earned (silent — no push spam).
            // Also covers time-based ones like "Anniversary" that no action triggers.
            $achievements->check($me, AchievementService::METRICS, silent: true);

            return response()->json([
                'success' => true,
                'data'    => $achievements->listFor($me),
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'ACHIEVEMENTS', $e, [], 'Failed to load achievements');
        }
    }
}
