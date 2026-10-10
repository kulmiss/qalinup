<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class FeaturedTopic extends Filter
{
    public $name = 'Featured';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $query->where('is_featured', $value === 'yes');
    }

    public function options(NovaRequest $request): array
    {
        return ['Featured' => 'yes', 'Not featured' => 'no'];
    }
}
