<?php

namespace App\Nova;

use Illuminate\Http\Request;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\Textarea;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Resource;

class Flashcard extends Resource
{
    public static $model = \App\Models\Flashcard::class;

    public static $title = 'term';

    public static $search = [
        'id',
        'term',
        'definition',
    ];

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            BelongsTo::make('Study Set', 'studySet', StudySet::class)
                ->sortable()
                ->searchable(),

            Text::make('Term')
                ->sortable()
                ->rules('required', 'max:255'),

            Textarea::make('Definition')
                ->rules('required')
                ->alwaysShow(),

            Number::make('Position')
                ->sortable()
                ->min(0)
                ->default(0)
                ->rules('required', 'integer', 'min:0'),

            DateTime::make('Created At')
                ->sortable()
                ->exceptOnForms(),

            DateTime::make('Updated At')
                ->sortable()
                ->exceptOnForms(),
        ];
    }

    public function cards(NovaRequest $request): array
    {
        return [];
    }

    public function filters(NovaRequest $request): array
    {
        return [];
    }

    public function lenses(NovaRequest $request): array
    {
        return [];
    }

    public function actions(NovaRequest $request): array
    {
        return [];
    }
}