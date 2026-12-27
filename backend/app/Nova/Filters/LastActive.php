<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class LastActive extends Filter
{
    public $name = 'Last active';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $query->where('last_active_at', '>=', now()->subDays((int) $value));
    }

    public function options(NovaRequest $request): array
    {
        return ['Today' => '1', 'Last 7 days' => '7', 'Last 30 days' => '30'];
    }
}
