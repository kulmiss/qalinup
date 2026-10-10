<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class AdSchedule extends Filter
{
    public $name = 'Schedule';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        $now = now();

        return match ($value) {
            'live'      => $query->live(),
            'scheduled' => $query->where('starts_at', '>', $now),
            'ended'     => $query->where('ends_at', '<', $now),
            default     => $query,
        };
    }

    public function options(NovaRequest $request): array
    {
        return ['Live now' => 'live', 'Scheduled' => 'scheduled', 'Ended' => 'ended'];
    }
}
