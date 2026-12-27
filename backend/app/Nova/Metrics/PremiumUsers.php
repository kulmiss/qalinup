<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Value;
use Laravel\Nova\Metrics\ValueResult;

class PremiumUsers extends Value
{
    use CachesForFiveMinutes;

    public $name = 'Premium Users (now)';

    public function calculate(NovaRequest $request): ValueResult
    {
        return $this->result(\App\Models\User::where('premium_until', '>', now())->count())->allowZeroResult();
    }
}
