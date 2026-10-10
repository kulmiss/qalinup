<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class PremiumStatus extends Filter
{
    public $name = 'Premium';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $value === 'premium'
            ? $query->where('premium_until', '>', now())
            : $query->where(fn ($q) => $q->whereNull('premium_until')->orWhere('premium_until', '<=', now()));
    }

    public function options(NovaRequest $request): array
    {
        return ['Premium' => 'premium', 'Free' => 'free'];
    }
}
