<?php

namespace App\Nova\Filters;

use Laravel\Nova\Filters\Filter;
use Laravel\Nova\Http\Requests\NovaRequest;

class PostVisibility extends Filter
{
    public $name = 'Visibility';

    public function apply(NovaRequest $request, $query, $value)
    {
        return $query->where('visible_to', $value);
    }

    public function options(NovaRequest $request)
    {
        return [
            'Public'           => 'everyone',
            'Anyone with link' => 'people_with_link',
            'Only me'          => 'just_me',
        ];
    }
}