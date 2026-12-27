<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Trend;
use Laravel\Nova\Metrics\TrendResult;
use Laravel\Nova\Nova;

class RevenuePerDay extends Trend
{
    use CachesForFiveMinutes;

    public $name = 'Revenue per Day';

    public function calculate(NovaRequest $request): TrendResult
    {
        return $this->sumByDays($request, \App\Models\Payment::where('status', 'paid'), 'amount')->showSumValue()->dollars();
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
