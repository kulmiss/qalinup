<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class UserCountry extends Filter
{
    public $name = 'Country';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $query->where('country', $value);
    }

    public function options(NovaRequest $request): array
    {
        return array_flip(\App\Nova\User::countryLabels());
    }
}
