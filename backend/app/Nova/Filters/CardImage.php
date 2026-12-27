<?php

namespace App\Nova\Filters;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class CardImage extends Filter
{
    public $name = 'Image';

    public function apply(NovaRequest $request, Builder $query, mixed $value): Builder
    {
        return $value === 'with'
            ? $query->whereNotNull('image_path')
            : $query->whereNull('image_path');
    }

    public function options(NovaRequest $request): array
    {
        return ['With image' => 'with', 'Text only' => 'without'];
    }
}
