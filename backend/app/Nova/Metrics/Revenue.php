<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Value;
use Laravel\Nova\Metrics\ValueResult;
use Laravel\Nova\Nova;

class Revenue extends Value
{
    use CachesForFiveMinutes;

    public $name = 'Revenue';

    public function calculate(NovaRequest $request): ValueResult
    {
        return $this->sum($request, \App\Models\Payment::where('status', 'paid'), 'amount')->dollars()->format('0,0.00');
    }

    public function ranges(): array
    {
        return [
            'TODAY' => Nova::__('Today'),
            7       => Nova::__('7 Days'),
            30      => Nova::__('30 Days'),
            'MTD'   => Nova::__('Month To Date'),
            'YTD'   => Nova::__('Year To Date'),
            'ALL'   => Nova::__('All Time'),
        ];
    }
}
