<?php

namespace App\Nova\Metrics;

use App\Models\SupportReport;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Partition;
use Laravel\Nova\Metrics\PartitionResult;

class SupportByAppVersion extends Partition
{
    use CachesForFiveMinutes;

    public $name = 'Support Reports by App Version';

    public function calculate(NovaRequest $request): PartitionResult
    {
        return $this->count($request, SupportReport::class, groupBy: 'app_version')
            ->label(fn ($value) => $value ?: 'Unknown');
    }
}
