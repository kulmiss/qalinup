<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class SubscriptionState extends Filter
{
    public $name = 'State';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $value === 'active'
            ? $query->where('ends_at', '>', now())
            : $query->where('ends_at', '<=', now());
    }

    public function options(NovaRequest $request): array
    {
        return ['Active' => 'active', 'Expired' => 'expired'];
    }
}
