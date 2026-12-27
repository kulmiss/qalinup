<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Value;
use Laravel\Nova\Metrics\ValueResult;

class ActiveSubscriptions extends Value
{
    use CachesForFiveMinutes;

    public $name = 'Active Subscriptions';

    public function calculate(NovaRequest $request): ValueResult
    {
        return $this->result(\App\Models\Subscription::where('ends_at', '>', now())->count())->allowZeroResult();
    }
}
