<?php

namespace App\Nova\Actions;

use App\Models\Post;
use App\Models\Report;
use App\Models\StudySet;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Laravel\Nova\Actions\Action;
use Laravel\Nova\Fields\ActionFields;
use Laravel\Nova\Http\Requests\NovaRequest;

class DismissReport extends Action
{
    public $name = 'Dismiss';

    public $confirmText = 'Keep the content and close this report? Auto-hidden content comes back once no reports are pending.';

    public $confirmButtonText = 'Dismiss';

    public function handle(ActionFields $fields, Collection $models)
    {
        $dismissed = 0;
        $unhidden  = 0;

        DB::transaction(function () use ($models, &$dismissed, &$unhidden) {
            foreach ($models as $report) {
                /** @var Report $report */

                // Only pending ones — don't overwrite an earlier decision.
                if ($report->status !== 'pending') {
                    continue;
                }

                $report->update([
                    'status'      => 'dismissed',
                    'reviewed_by' => Auth::id(),
                    'reviewed_at' => now(),
                ]);
                $dismissed++;

                /** @var Post|StudySet|null $item */
                $item = $report->reportable()->withTrashed()->first();

                // Auto-hidden by reports, and no reports left pending:
                // the reports were wrong, so bring it back.
                $stillPending = Report::where('reportable_type', $report->reportable_type)
                    ->where('reportable_id', $report->reportable_id)
                    ->where('status', 'pending')
                    ->exists();

                if ($item && $item->trashed() && $item->auto_hidden_at && !$stillPending) {
                    $item->restore();
                    $item->forceFill(['auto_hidden_at' => null])->save();
                    $unhidden++;

                    Log::warning('[REPORT] Auto-hidden content restored on dismiss', [
                        'reportable'    => class_basename($report->reportable_type),
                        'reportable_id' => $report->reportable_id,
                        'moderator_id'  => Auth::id(),
                    ]);
                }
            }
        });

        if ($dismissed === 0) {
            return Action::danger('Nothing to dismiss — already reviewed.');
        }

        return Action::message(
            "Dismissed {$dismissed} report(s)" . ($unhidden ? ", un-hid {$unhidden} item(s)." : '.')
        );
    }

    public function fields(NovaRequest $request): array
    {
        return [];
    }
}
