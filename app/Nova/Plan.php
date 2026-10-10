<?php

namespace App\Nova;

use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\Currency;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Http\Requests\NovaRequest;

class Plan extends Resource
{
    public static $model = \App\Models\Plan::class;

    public static $title = 'name';

    public static $search = ['id', 'name'];

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            Text::make('Name')
                ->sortable()
                ->rules('required', 'max:50'),

            // Currency::make('Price')
            //     ->currency('USD')
            //     ->sortable()
            //     ->rules('required', 'numeric', 'min:0'),

            Number::make('Price')
                ->step(0.01)
                ->displayUsing(fn($value) => '$' . number_format($value, 2))
                ->sortable()
                ->rules('required', 'numeric', 'min:0'),

            Number::make('Days')
                ->help('How long the plan lasts, e.g. 30 or 365.')
                ->rules('required', 'integer', 'min:1'),

            Number::make('Trial days')
                ->default(0)
                ->help('0 = no free trial.')
                ->rules('required', 'integer', 'min:0'),

            Boolean::make('Active', 'is_active')
                ->default(true),
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\ActiveStatus,
        ];
    }
}
