<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class TrialFilter extends Filter
{
    public $name = 'Type';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $query->where('is_trial', $value === 'trial');
    }

    public function options(NovaRequest $request): array
    {
        return ['Paid' => 'paid', 'Trial' => 'trial'];
    }
}
