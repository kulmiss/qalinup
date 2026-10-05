<?php

namespace App\Nova;

use Laravel\Nova\Fields\Badge;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Http\Requests\NovaRequest;

class Subscription extends Resource
{
    public static $model = \App\Models\Subscription::class;

    public static $title = 'id';

    public static $search = ['id'];

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            BelongsTo::make('User')->searchable(),

            BelongsTo::make('Plan'),

            BelongsTo::make('Payment')->nullable()->onlyOnDetail(),

            Boolean::make('Trial', 'is_trial'),

            DateTime::make('Starts at')
                ->nullable()
                ->sortable()
                ->help('Leave empty to start now (or after current premium ends).'),

            DateTime::make('Ends at')
                ->nullable()
                ->sortable()
                ->help('Leave empty to use the plan length.'),

            Badge::make('State', fn() => $this->ends_at?->isFuture() ? 'Active' : 'Expired')
                ->map([
                    'Active' => 'success',
                    'Expired' => 'danger',
                ]),
        ];
    }
}
