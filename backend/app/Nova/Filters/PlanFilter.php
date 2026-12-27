<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class PlanFilter extends Filter
{
    public $name = 'Plan';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $query->where('plan_id', $value);
    }

    public function options(NovaRequest $request): array
    {
        return \App\Models\Plan::orderBy('name')->pluck('id', 'name')->all();
    }
}
