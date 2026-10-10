<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Value;
use Laravel\Nova\Metrics\ValueResult;

class LiveAds extends Value
{
    use CachesForFiveMinutes;

    public $name = 'Live Ads';

    public function calculate(NovaRequest $request): ValueResult
    {
        return $this->result(\App\Models\SponsoredAd::live()->count())->allowZeroResult();
    }
}
