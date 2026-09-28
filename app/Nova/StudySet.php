<?php

namespace App\Nova;

use Illuminate\Http\Request;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\Textarea;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\HasMany;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Resource;

class StudySet extends Resource
{
    public static $model = \App\Models\StudySet::class;

    public static $title = 'title';

    public static $search = [
        'id',
        'title',
        'description',
    ];

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            BelongsTo::make('User')
                ->sortable()
                ->searchable(),

            Text::make('Title')
                ->sortable()
                ->rules('required', 'max:255'),

            Textarea::make('Description')
                ->nullable()
                ->hideFromIndex(),

            Select::make('Visible To')
                ->options([
                    'everyone' => 'Everyone',
                    'just_me' => 'Just me',
                    'people_with_link' => 'People with link',
                ])
                ->displayUsingLabels()
                ->sortable()
                ->rules('required'),

            Select::make('Editable By')
                ->options([
                    'just_me' => 'Just me',
                    'people_with_permission' => 'People with permission',
                ])
                ->displayUsingLabels()
                ->sortable()
                ->rules('required'),

            HasMany::make('Flashcards'),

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