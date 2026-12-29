<?php

namespace App\Nova;

use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Http\Requests\NovaRequest;

class Achievement extends Resource
{
    public static $model = \App\Models\Achievement::class;

    public static $title = 'title';

    public static $search = ['key', 'title'];

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),
            Text::make('Icon')->rules('required', 'max:16'),
            Text::make('Title')->sortable()->rules('required', 'max:60'),
            Text::make('Key')->rules('required', 'max:50')
                ->creationRules('unique:achievements,key')
                ->updateRules('unique:achievements,key,{{resourceId}}'),
            Text::make('Description')->rules('required', 'max:255'),
            Select::make('Metric')->options([
                'sets_created'   => 'Sets created',
                'cards_created'  => 'Flashcards written',
                'posts_created'  => 'Posts shared',
                'photos_posted'  => 'Photos posted',
                'likes_received' => 'Likes received',
                'likes_given'    => 'Likes given',
                'topics_used'    => 'Different topics used',
                'study_sessions'            => 'Study sessions',
                'cards_studied'             => 'Cards studied',
                'study_streak'              => 'Best streak (days in a row)',
                'study_days'                => 'Days studied',
                'sets_studied'              => 'Different sets studied',
                'others_sets_studied'       => "Other people's sets studied",
                'my_sets_studied_by_others' => 'People who studied my sets',
                'night_sessions'            => 'Sessions after 11 pm',
                'early_sessions'            => 'Sessions 5–7 am',
                'friday_sessions'           => 'Fridays studied',
                'account_age_days'          => 'Days as a member',
                'largest_set'               => 'Cards in largest set',
            ])->displayUsingLabels()->rules('required'),
            Number::make('Goal')->min(1)->rules('required', 'integer', 'min:1', 'max:4000000000'),
            Number::make('Position')->default(0)->min(0)->sortable()
                ->rules('required', 'integer', 'min:0', 'max:65535'),
            Boolean::make('Active', 'is_active'),
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\ActiveStatus,
        ];
    }
}
