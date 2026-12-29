<?php

namespace App\Nova;

use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Image;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\Textarea;
use Laravel\Nova\Fields\URL;
use Laravel\Nova\Http\Requests\NovaRequest;

class SponsoredAd extends Resource
{
    public static $model = \App\Models\SponsoredAd::class;

    public static $title = 'title';

    public static $search = ['id', 'advertiser', 'title'];

    public static function label()
    {
        return 'Sponsored Ads';
    }

    public function fields(NovaRequest $request)
    {
        return [
            ID::make()->sortable(),

            Image::make('Logo')->disk('public')->path('ads/logos')
                ->prunable()->rounded(),

            Text::make('Advertiser')->sortable()->rules('required', 'max:120'),

            Text::make('Title')->rules('required', 'max:120'),
            Text::make('Title (Somali)', 'title_so')->rules('nullable', 'max:120')->hideFromIndex()
                ->help('Shown to users with the app in Somali. Empty = English title.'),

            Textarea::make('Body')->rules('nullable', 'max:300')->alwaysShow(),
            Textarea::make('Body (Somali)', 'body_so')->rules('nullable', 'max:300')->alwaysShow(),

            Image::make('Image')->disk('public')->path('ads/images')
                ->prunable()
                ->help('16:9 works best, e.g. 1200×675.'),

            Text::make('CTA label', 'cta_label')
                ->default('Learn more')->rules('required', 'max:30'),
            Text::make('CTA label (Somali)', 'cta_label_so')->rules('nullable', 'max:30')->hideFromIndex()
                ->help('e.g. "Wax badan ogow".'),

            URL::make('Link', 'url')->rules('required', 'url', 'max:255'),

            Boolean::make('Active')->default(true)->sortable(),

            Number::make('Priority')->default(0)->min(0)->sortable()
                ->rules('required', 'integer', 'min:0', 'max:65535')
                ->help('Higher priority ads are picked first.'),

            DateTime::make('Starts at')->nullable()->hideFromIndex()->rules(self::dateRules()),
            DateTime::make('Ends at')->nullable()->sortable()->rules(self::dateRules()),

            Number::make('Impressions')->exceptOnForms()->sortable(),
            Number::make('Clicks')->exceptOnForms()->sortable(),
            Text::make('CTR', fn () => $this->ctr . '%')->exceptOnForms(),
        ];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            new Metrics\LiveAds,
            new Metrics\AdImpressions,
            new Metrics\AdClicks,
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\AdSchedule,
            new Filters\ActiveStatus,
        ];
    }

    public function actions(NovaRequest $request): array
    {
        return [
            Actions\ToggleAdActive::make()
                ->showInline()
                ->withoutConfirmation(),
        ];
    }
}
