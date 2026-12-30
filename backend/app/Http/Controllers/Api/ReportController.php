<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Post;
use App\Models\Report;
use App\Models\StudySet;
use App\Support\ApiLogging;
use App\Support\ResolvesAppConfig;
use App\Support\MaxLetters;
use App\Support\Race;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class ReportController extends Controller
{
    use ApiLogging, ResolvesAppConfig;

    /** configs key: pending reports needed to auto-hide. 0 disables it. */
    public const THRESHOLD_KEY = 'report_auto_hide_threshold';

    /** Used when the config row is missing or not a number. */
    private const DEFAULT_THRESHOLD = 3;

    /**
     * Report a post or a flashcard set.
     * POST /api/v1/reports  {type: post|set, id, reason, details?}
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'type'    => 'required|in:post,set',
            'id'      => 'required|integer',
            'reason'  => 'required|in:' . implode(',', Report::REASONS),
            'details' => ['nullable', 'string', new MaxLetters(500)],
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        try {
            $me    = $request->user()->id;
            $model = $request->type === 'post' ? Post::class : StudySet::class;

            // Only things you can actually see can be reported
            // (already-hidden items are trashed, so they 404 here).
            /** @var Post|StudySet|null $item */
            $item = $model::openableBy($me)->find($request->id);
            if (!$item) {
                return response()->json(['status' => false, 'message' => 'Not found'], 404);
            }

            if ($item->user_id === $me) {
                return response()->json([
                    'status' => false,
                    'message' => "You can't report your own content.",
                ], 422);
            }

            // Reporting twice just updates your earlier report.
            $report = Race::run(fn () => Report::updateOrCreate(
                [
                    'reporter_id'     => $me,
                    'reportable_type' => $model,
                    'reportable_id'   => $item->id,
                ],
                [
                    'reason'  => $request->reason,
                    'details' => $request->details,
                    'status'  => 'pending',
                ],
            ));

            // One row per reporter (unique index), so this counts people.
            $pending   = $item->reports()->where('status', 'pending')->count();
            $threshold = $this->configInt(self::THRESHOLD_KEY, self::DEFAULT_THRESHOLD);
            $hidden    = false;

            if ($threshold > 0 && $pending >= $threshold) {
                DB::transaction(function () use ($item) {
                    // Flag first: delete() only writes deleted_at.
                    $item->forceFill(['auto_hidden_at' => now()])->save();
                    $item->delete();
                });
                $hidden = true;
            }

            // Operator-visible; an auto-hide is worth noticing in the log.
            $this->warn($request, 'REPORT', $hidden ? 'Content AUTO-HIDDEN' : 'Content reported', [
                'report_id' => $report->id,
                'type'      => $request->type,
                'item_id'   => $item->id,
                'reason'    => $request->reason,
                'pending'   => $pending,
                'threshold' => $threshold,
            ]);

            // Same answer either way: reporters can't tell whether their
            // report tipped the item over, so the threshold can't be gamed.
            return response()->json([
                'status' => true,
                'message' => 'Report received',
                'data'    => ['id' => $report->id],
            ], 201);
        } catch (\Throwable $e) {
            return $this->fail($request, 'REPORT', $e, [], 'Failed to send report');
        }
    }
}
