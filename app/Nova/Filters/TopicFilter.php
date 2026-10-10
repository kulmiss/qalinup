<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class TopicFilter extends Filter
{
    public $name = 'Topic';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $query->whereHas('topics', fn ($q) => $q->where('topics.id', $value));
    }

    public function options(NovaRequest $request): array
    {
        return \App\Models\Topic::where('is_active', true)->orderBy('name')->pluck('id', 'name')->all();
    }
}
