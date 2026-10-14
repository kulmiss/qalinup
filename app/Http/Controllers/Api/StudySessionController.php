<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\StudySession;
use App\Models\StudySet;
use App\Services\AchievementService;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class StudySessionController extends Controller
{
    use ApiLogging;

    /** Study modes the app sends. Shown as a ✓ on the set page. */
    public const MODES = ['flashcards', 'test', 'match', 'true_false', 'memory', 'speed_round'];

    /**
     * A finished study session (any study mode).
     * POST /api/v1/study-sessions
     *   {study_set_id, cards_count, duration_seconds, local_date, local_hour, mode?}
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'study_set_id'     => 'required|integer',
            'cards_count'      => 'required|integer|min:1|max:1000',
            'duration_seconds' => 'nullable|integer|min:0|max:86400',
            'local_date'       => 'required|date_format:Y-m-d',
            'local_hour'       => 'required|integer|min:0|max:23',
            'mode'             => 'nullable|string|in:' . implode(',', self::MODES),
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Invalid session'], 422);
        }

        try {
            $me   = $request->user()->id;
            $mode = $request->input('mode'); // null from older app versions

            // Only sets you can actually see.
            $set = StudySet::where(fn ($q) => $q->where('visible_to', '!=', 'just_me')->orWhere('user_id', $me))
                ->find($request->study_set_id);
            if (!$set) {
                return response()->json(['success' => false, 'message' => 'Set not found'], 404);
            }

            // The phone's date must be close to real time (timezones are
            // at most ~1 day apart) — stops faking streaks by changing it.
            $localDate = Carbon::parse($request->local_date);
            if (abs($localDate->diffInDays(now()->startOfDay(), false)) > 1) {
                return response()->json(['success' => false, 'message' => 'Invalid date'], 422);
            }

            // Ignore rapid duplicates (same set and mode within 20 seconds).
            // Per mode, so a quick Match right after Flashcards still counts.
            $recent = StudySession::where('user_id', $me)
                ->where('study_set_id', $set->id)
                ->where('mode', $mode)
                ->where('created_at', '>', now()->subSeconds(20))
                ->exists();
            if ($recent) {
                return response()->json(['success' => true, 'data' => ['duplicate' => true]]);
            }

            StudySession::create([
                'user_id'          => $me,
                'study_set_id'     => $set->id,
                'set_owner_id'     => $set->user_id,
                'mode'             => $mode,
                'cards_count'      => min((int) $request->cards_count, 1000),
                'duration_seconds' => (int) $request->input('duration_seconds', 0),
                'local_date'       => $localDate->toDateString(),
                'local_hour'       => (int) $request->local_hour,
                'weekday'          => $localDate->dayOfWeekIso,
            ]);

            $this->debug($request, 'STUDY', 'Study session logged', [
                'study_set_id' => $set->id,
                'mode'         => $mode,
                'cards'        => (int) $request->cards_count,
            ]);

            // Achievements after the response: yours, and the set owner's.
            $ownerId = $set->user_id;
            dispatch(function () use ($me, $ownerId) {
                $service = app(AchievementService::class);
                $service->check($me, AchievementService::STUDY_METRICS);
                if ($ownerId !== $me) {
                    $service->check($ownerId, ['my_sets_studied_by_others']);
                }
            })->afterResponse();

            return response()->json(['success' => true], 201);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDY', $e, [], 'Failed to log study session');
        }
    }

    /**
     * Modes you've played on a set, for the ✓ on the set page.
     * Use in the set detail response:
     *   'modes_played' => StudySessionController::modesPlayed($userId, $set->id),
     */
    public static function modesPlayed(int $userId, int $setId, bool $sinceReset = false): array
    {
        // $sinceReset: only games after the user's last "Reset progress"
        // (for the ✓). Without it: every game ever (for free-play locks).
        $resetAt = $sinceReset
            ? DB::table('study_set_resets')
                ->where('user_id', $userId)
                ->where('study_set_id', $setId)
                ->value('reset_at')
            : null;

        return StudySession::where('user_id', $userId)
            ->where('study_set_id', $setId)
            ->whereNotNull('mode')
            ->when($resetAt, fn ($q) => $q->where('created_at', '>', $resetAt))
            ->distinct()
            ->pluck('mode')
            ->values()
            ->all();
    }
}