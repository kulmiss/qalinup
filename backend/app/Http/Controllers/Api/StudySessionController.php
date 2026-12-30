<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\StudySession;
use App\Models\StudySet;
use App\Services\AchievementService;
use App\Support\ApiLogging;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class StudySessionController extends Controller
{
    use ApiLogging;

    /** Study modes the app sends. Shown as a ✓ on the set page. */
    public const MODES = ['flashcards', 'test', 'match', 'true_false', 'memory', 'speed_round'];

    /** A session studied offline may be sent up to this many days later. */
    public const MAX_LATE_DAYS = 7;

    /** Phone clocks run a little ahead: this much "future" counts as now. */
    private const CLOCK_SLACK_MINUTES = 5;

    /** Longest time saved for one session: a day. */
    private const MAX_SECONDS = 86400;

    /**
     * A finished study session (any study mode).
     * POST /api/v1/study-sessions
     *   {study_set_id, cards_count, duration_seconds, local_date, local_hour, mode?,
     *    client_id?, studied_at?}
     *
     * client_id:  the app's own id (uuid) for this session. Sending the same
     *             one again is fine: it's saved once.
     * studied_at: when it was really studied, for sessions saved offline.
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'study_set_id'     => 'required|integer',
            'cards_count'      => 'required|integer|min:1|max:1000',
            'duration_seconds' => 'nullable|integer',
            'local_date'       => 'required|date_format:Y-m-d',
            'local_hour'       => 'required|integer|min:0|max:23',
            'mode'             => 'nullable|string|in:' . implode(',', self::MODES),
            'client_id'        => 'nullable|string|uuid',
            'studied_at'       => 'nullable|string|max:40|date',
        ]);
        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Invalid session'], 422);
        }

        try {
            $me   = $request->user()->id;
            $mode = $request->input('mode'); // null from older app versions
            $clientId = strtolower((string) $request->input('client_id')) ?: null;

            // Sent before (the answer got lost on the way): already saved.
            if ($clientId && StudySession::where('user_id', $me)->where('client_id', $clientId)->exists()) {
                return $this->alreadySaved();
            }

            // Only sets you can actually see.
            $set = StudySet::openableBy($me)->find($request->study_set_id);
            if (!$set) {
                return response()->json(['status' => false, 'message' => 'Set not found'], 404);
            }

            // Studied offline and sent later: only recent, never in the future.
            $studiedAt = null;
            if (filled($request->input('studied_at'))) {
                $studiedAt = Carbon::parse($request->input('studied_at'))->setTimezone(config('app.timezone'));
                if ($studiedAt->gt(now()->addMinutes(self::CLOCK_SLACK_MINUTES))) {
                    return response()->json(['status' => false, 'message' => "The study time is in the future. Check your phone's date and time."], 422);
                }
                if ($studiedAt->lt(now()->subDays(self::MAX_LATE_DAYS))) {
                    return response()->json(['status' => false, 'message' => 'This study session is too old to save.'], 422);
                }
                $studiedAt = $studiedAt->min(now());
            }
            $at = $studiedAt ?? now();

            // The phone's date must be close to real time (timezones are
            // at most ~1 day apart) — stops faking streaks by changing it.
            $localDate = Carbon::parse($request->local_date);
            if (abs($localDate->diffInDays($at->copy()->startOfDay(), false)) > 1) {
                return response()->json(['status' => false, 'message' => 'Invalid date'], 422);
            }

            // Ignore rapid duplicates (same set and mode within 20 seconds).
            // Per mode, so a quick Match right after Flashcards still counts.
            // Sessions with a client_id don't need this: the id is exact.
            $recent = ! $clientId && StudySession::where('user_id', $me)
                ->where('study_set_id', $set->id)
                ->where('mode', $mode)
                ->where('created_at', '>', $at->copy()->subSeconds(20))
                ->when($studiedAt, fn ($q) => $q->where('created_at', '<', $at->copy()->addSeconds(20)))
                ->exists();
            if ($recent) {
                return $this->alreadySaved();
            }

            $session = new StudySession([
                'user_id'          => $me,
                'study_set_id'     => $set->id,
                'set_owner_id'     => $set->user_id,
                'mode'             => $mode,
                'cards_count'      => min((int) $request->cards_count, 1000),
                // Left open overnight, or the phone's clock was corrected: the
                // session itself is real.
                'duration_seconds' => max(0, min((int) $request->input('duration_seconds', 0), self::MAX_SECONDS)),
                'local_date'       => $localDate->toDateString(),
                'local_hour'       => (int) $request->local_hour,
                'weekday'          => $localDate->dayOfWeekIso,
                'client_id'        => $clientId,
            ]);
            $session->created_at = $at; // lists and streaks use the real time
            try {
                $session->save();
            } catch (UniqueConstraintViolationException) {
                return $this->alreadySaved(); // the same session, twice at once
            }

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

            return response()->json(['status' => true], 201);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDY', $e, [], 'Failed to log study session');
        }
    }

    private function alreadySaved()
    {
        return response()->json(['status' => true, 'data' => ['duplicate' => true]]);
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