<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class UserRole extends Filter
{
    public $name = 'Role';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $value === 'admin'
            ? $query->where('is_admin', true)
            : $query->where(fn ($q) => $q->where('is_admin', false)->orWhereNull('is_admin'));
    }

    public function options(NovaRequest $request): array
    {
        return ['Admins' => 'admin', 'Students' => 'user'];
    }
}
