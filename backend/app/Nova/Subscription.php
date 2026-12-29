<?php

namespace App\Nova;

use Illuminate\Contracts\Database\Eloquent\Builder;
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

    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        return $query->with(['user', 'plan']);
    }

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
                ->rules(self::dateRules())
                ->updateRules('required')
                ->help('Leave empty to start now (or after current premium ends).'),

            DateTime::make('Ends at')
                ->nullable()
                ->sortable()
                ->rules(self::dateRules())
                ->updateRules('required')
                ->help('Leave empty to use the plan length.'),

            Badge::make('State', fn() => $this->ends_at?->isFuture() ? 'Active' : 'Expired')
                ->map([
                    'Active' => 'success',
                    'Expired' => 'danger',
                ]),
        ];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            new Metrics\ActiveSubscriptions,
            new Metrics\PremiumUsers,
            new Metrics\SubscriptionsByPlan,
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\SubscriptionState,
            new Filters\TrialFilter,
            new Filters\PlanFilter,
        ];
    }
}
