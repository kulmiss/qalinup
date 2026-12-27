<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class UserLevel extends Filter
{
    public $name = 'Level';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $query->where('level', $value);
    }

    public function options(NovaRequest $request): array
    {
        return array_flip(\App\Nova\User::LEVEL_LABELS);
    }
}
