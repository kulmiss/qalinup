<?php

namespace App\Nova\Metrics;

use App\Models\User;
use App\Nova\User as UserResource;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Partition;
use Laravel\Nova\Metrics\PartitionResult;

class UsersByLevel extends Partition
{
    use CachesForFiveMinutes;

    public $name = 'Users by Level';

    public function calculate(NovaRequest $request): PartitionResult
    {
        return $this->count($request, User::class, groupBy: 'level')
            ->label(fn ($value) => UserResource::LEVEL_LABELS[$value] ?? 'Not set');
    }
}
