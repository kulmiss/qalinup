<?php

namespace App\Nova\Metrics;

use App\Models\Plan;
use App\Models\Subscription;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Partition;
use Laravel\Nova\Metrics\PartitionResult;

class SubscriptionsByPlan extends Partition
{
    use CachesForFiveMinutes;

    public $name = 'Active Subscriptions by Plan';

    public function calculate(NovaRequest $request): PartitionResult
    {
        $plans = Plan::pluck('name', 'id');

        return $this->count(
            $request,
            Subscription::where('ends_at', '>', now()),
            groupBy: 'plan_id',
        )->label(fn ($value) => $plans[$value] ?? "Plan #{$value}");
    }
}
