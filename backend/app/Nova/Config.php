<?php

namespace App\Nova;

use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\Textarea;
use Illuminate\Database\Eloquent\Builder;
use Laravel\Nova\Http\Requests\NovaRequest;
use Illuminate\Validation\Rule;

class Config extends Resource
{
    public static $model = \App\Models\Config::class;
    
    public static $clickAction = 'edit';

    public static $title = 'key'; // Displays the 'key' as the resource title

    public static $search = [
        'id',
        'key',
        'value',
        'description',
    ];

    public function fields(NovaRequest $request)
    {
        return [
            ID::make()->sortable(),

            Text::make('Key')
                ->sortable()
                ->creationRules([
                    Rule::unique('configs', 'key'),
                ])
                ->updateRules([
                    Rule::unique('configs', 'key')
                        ->ignore($this->resource?->id),
                ])
                ->rules('required', 'max:255'),

            Text::make('Value')
                ->onlyOnIndex()
                ->nullable(),

            Textarea::make('Value')
                ->rows(3)
                ->nullable(),

            Text::make('Description')
                ->onlyOnForms()
                ->nullable(),
                
            Text::make('Description')
                ->onlyOnDetail()
                ->nullable(),
        ];
    }

    public static function redirectAfterUpdate(NovaRequest $request, $resource)
    {
        return '/resources/' . static::uriKey();
    }

    public static function redirectAfterCreate(NovaRequest $request, $resource)
    {
        return '/resources/' . static::uriKey();
    }
}