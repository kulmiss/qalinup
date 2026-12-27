<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;
use Laravel\Nova\Filters\DateFilter;
use Laravel\Nova\Http\Requests\NovaRequest;

class CreatedFrom extends DateFilter
{
    public $name = 'Created from';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        $column = $query->getModel()->qualifyColumn('created_at');

        return $query->where($column, '>=', Carbon::parse($value)->startOfDay());
    }
}
