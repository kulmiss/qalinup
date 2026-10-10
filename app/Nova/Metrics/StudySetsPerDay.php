<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Trend;
use Laravel\Nova\Metrics\TrendResult;
use Laravel\Nova\Nova;

class StudySetsPerDay extends Trend
{
    use CachesForFiveMinutes;

    public $name = 'Sets per Day';

    public function calculate(NovaRequest $request): TrendResult
    {
        return $this->countByDays($request, \App\Models\StudySet::class)->showSumValue();
    }

    public function ranges(): array
    {
        return [
            7  => Nova::__('7 Days'),
            30 => Nova::__('30 Days'),
            90 => Nova::__('90 Days'),
        ];
    }
}
