<?php

namespace App\Nova\Metrics;

use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Value;
use Laravel\Nova\Metrics\ValueResult;

class AdImpressions extends Value
{
    use CachesForFiveMinutes;

    public $name = 'Ad Impressions (all time)';

    public function calculate(NovaRequest $request): ValueResult
    {
        return $this->result((int) \App\Models\SponsoredAd::sum('impressions'))->allowZeroResult();
    }
}
