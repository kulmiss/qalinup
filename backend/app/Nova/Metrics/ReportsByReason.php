<?php

namespace App\Nova\Metrics;

use App\Models\Report;
use Illuminate\Support\Str;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Partition;
use Laravel\Nova\Metrics\PartitionResult;

class ReportsByReason extends Partition
{
    use CachesForFiveMinutes;

    public $name = 'Reports by Reason';

    public function calculate(NovaRequest $request): PartitionResult
    {
        return $this->count($request, Report::class, groupBy: 'reason')
            ->label(fn ($value) => Str::headline((string) $value));
    }
}
