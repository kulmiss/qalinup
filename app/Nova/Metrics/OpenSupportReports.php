<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Value;
use Laravel\Nova\Metrics\ValueResult;

class OpenSupportReports extends Value
{
    use CachesForFiveMinutes;

    public $name = 'Open Support Reports';

    public function calculate(NovaRequest $request): ValueResult
    {
        return $this->result(\App\Models\SupportReport::where('status', 'open')->count())->allowZeroResult();
    }
}
