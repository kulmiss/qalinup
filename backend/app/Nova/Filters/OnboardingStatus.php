<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class OnboardingStatus extends Filter
{
    public $name = 'Onboarding';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $value === 'done'
            ? $query->whereNotNull('onboarded_at')
            : $query->whereNull('onboarded_at');
    }

    public function options(NovaRequest $request): array
    {
        return ['Finished' => 'done', 'Not finished' => 'pending'];
    }
}
