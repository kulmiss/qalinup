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

class RestoreReportedContent extends Action
{
    public $name = 'Restore content';

    public $confirmText = 'Bring this item back into the app?';

    public $confirmButtonText = 'Restore';

    public function handle(ActionFields $fields, Collection $models)
    {
        $restored = 0;

        DB::transaction(function () use ($models, &$restored) {
            foreach ($models as $report) {
                /** @var Report $report */

                // Only reports whose content was removed can be restored.
                if ($report->status !== 'removed') {
                    continue;
                }

                /** @var Post|StudySet|null $item */
                $item = $report->reportable()->withTrashed()->first();

                if ($item && $item->trashed()) {
                    $item->restore();
                }
                $item?->forceFill(['auto_hidden_at' => null])->save();

                // The content is back, so its removed reports become dismissed.
                Report::where('reportable_type', $report->reportable_type)
                    ->where('reportable_id', $report->reportable_id)
                    ->where('status', 'removed')
                    ->update([
                        'status'      => 'dismissed',
                        'reviewed_by' => Auth::id(),
                        'reviewed_at' => now(),
                    ]);

                $restored++;

                Log::warning('[REPORT] Content restored by moderator', [
                    'report_id'     => $report->id,
                    'reportable'    => class_basename($report->reportable_type),
                    'reportable_id' => $report->reportable_id,
                    'moderator_id'  => Auth::id(),
                ]);
            }
        });

        return $restored > 0
            ? Action::message("Restored {$restored} item(s).")
            : Action::danger('Nothing to restore — those reports were not removed.');
    }

    public function fields(NovaRequest $request): array
    {
        return [];
    }
}
