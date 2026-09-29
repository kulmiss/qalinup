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

class RemoveReportedContent extends Action
{
    public $name = 'Remove content';

    public $confirmText = 'Hide this item from everyone and close all its pending reports? It can be restored later.';

    public $confirmButtonText = 'Remove';

    public function handle(ActionFields $fields, Collection $models)
    {
        $removed = 0;

        DB::transaction(function () use ($models, &$removed) {
            foreach ($models as $report) {
                /** @var Report $report */

                // Only act on pending reports; already-handled ones are skipped.
                if ($report->status !== 'pending') {
                    continue;
                }

                /** @var Post|StudySet|null $item */
                $item = $report->reportable()->withTrashed()->first();

                if ($item) {
                    // A moderator decided: clear the auto flag so a later
                    // dismiss can't bring it back by accident.
                    $item->forceFill(['auto_hidden_at' => null])->save();

                    if (!$item->trashed()) {
                        $item->delete();
                    }
                }

                // Close every pending report on the same item in one go.
                Report::where('reportable_type', $report->reportable_type)
                    ->where('reportable_id', $report->reportable_id)
                    ->where('status', 'pending')
                    ->update([
                        'status'      => 'removed',
                        'reviewed_by' => Auth::id(),
                        'reviewed_at' => now(),
                    ]);

                $removed++;

                Log::warning('[REPORT] Content removed by moderator', [
                    'report_id'     => $report->id,
                    'reportable'    => class_basename($report->reportable_type),
                    'reportable_id' => $report->reportable_id,
                    'moderator_id'  => Auth::id(),
                ]);
            }
        });

        return $removed > 0
            ? Action::message("Removed {$removed} item(s).")
            : Action::danger('Nothing removed — those reports were already handled.');
    }

    public function fields(NovaRequest $request): array
    {
        return [];
    }
}
