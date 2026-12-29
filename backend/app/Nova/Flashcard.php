<?php

namespace App\Nova;

use Illuminate\Http\Request;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\Textarea;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\DateTime;
use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Http\Requests\NovaRequest;

class Flashcard extends Resource
{
    public static $model = \App\Models\Flashcard::class;

    public static $title = 'term';

    public static $search = [
        'id',
        'term',
        'definition',
    ];

    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        return $query->with('studySet');
    }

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
                ->rules('required', 'integer', 'min:0', 'max:4000000000'),

            DateTime::make('Created At')
                ->sortable()
                ->exceptOnForms(),

            DateTime::make('Updated At')
                ->sortable()
                ->exceptOnForms(),
        ];
    }



    public function lenses(NovaRequest $request): array
    {
        return [];
    }

    public function actions(NovaRequest $request): array
    {
        return [];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            new Metrics\NewFlashcards,
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\CardImage,
            new Filters\CreatedFrom,
            new Filters\CreatedUntil,
        ];
    }
}
