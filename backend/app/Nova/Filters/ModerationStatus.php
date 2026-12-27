<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class ModerationStatus extends Filter
{
    public $name = 'Moderation';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        /** @var \Illuminate\Database\Eloquent\Builder $query */
        $pending = fn ($q) => $q->where('status', 'pending');

        return match ($value) {
            'active'      => $query->whereDoesntHave('reports', $pending),
            'reported'    => $query->whereHas('reports', $pending),
            'auto_hidden' => $query->onlyTrashed()->whereNotNull('auto_hidden_at'),
            'removed'     => $query->onlyTrashed()->whereNull('auto_hidden_at'),
            default       => $query,
        };
    }

    public function options(NovaRequest $request): array
    {
        return [
            'Active'      => 'active',
            'Reported'    => 'reported',
            'Auto-hidden' => 'auto_hidden',
            'Removed'     => 'removed',
        ];
    }
}