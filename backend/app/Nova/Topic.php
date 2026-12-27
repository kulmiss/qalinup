<?php

namespace App\Nova;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\Slug;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Http\Requests\NovaRequest;

class Topic extends Resource
{
    public static $model = \App\Models\Topic::class;

    public static $title = 'name';

    public static $search = ['id', 'name', 'slug'];

    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        /** @var \Illuminate\Database\Eloquent\Builder $query */
        return $query->withCount(['posts', 'studySets as sets_count']);
    }

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            Text::make('Name')
                ->sortable()
                ->rules('required', 'max:40'),

            Slug::make('Slug')
                ->from('Name')
                ->rules('required', 'max:50')
                ->creationRules('unique:topics,slug')
                ->updateRules('unique:topics,slug,{{resourceId}}'),

            Boolean::make('Featured', 'is_featured')
                ->help('Featured topics show first in the app.'),

            Boolean::make('Active', 'is_active')
                ->default(true)
                ->help('Turn off to block a topic: it disappears and can’t be used again.'),

            Number::make('Posts', 'posts_count')
                ->onlyOnIndex()
                ->sortable(),

            Number::make('Sets', 'sets_count')
                ->onlyOnIndex()
                ->sortable(),

            BelongsTo::make('Created by', 'creator', User::class)
                ->nullable()
                ->onlyOnDetail(),

            DateTime::make('Created', 'created_at')
                ->sortable()
                ->exceptOnForms(),
        ];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            (new Metrics\TopTopics)->width('1/2'),
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\ActiveStatus,
            new Filters\FeaturedTopic,
        ];
    }
}
