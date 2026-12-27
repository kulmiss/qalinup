<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class ActiveStatus extends Filter
{
    public $name = 'Active';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        // Topics, plans and achievements use is_active; ads use active.
        $column = $query->getModel() instanceof \App\Models\SponsoredAd ? 'active' : 'is_active';

        return $query->where($column, $value === 'yes');
    }

    public function options(NovaRequest $request): array
    {
        return ['Active' => 'yes', 'Inactive' => 'no'];
    }
}
