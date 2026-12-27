<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Value;
use Laravel\Nova\Metrics\ValueResult;
use Laravel\Nova\Nova;

class ActiveUsers extends Value
{
    use CachesForFiveMinutes;

    public $name = 'Active Users';

    public function calculate(NovaRequest $request): ValueResult
    {
        return $this->count($request, \App\Models\User::class, null, 'last_active_at');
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
