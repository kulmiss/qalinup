<?php

namespace App\Nova;

use App\Models\Payment as PaymentModel;
use App\Models\Subscription as SubscriptionModel;
use Illuminate\Http\Request;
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
                ->rules('required', 'numeric', 'min:0', 'max:999999'),

            Number::make('Days')
                ->help('How long the plan lasts, e.g. 30 or 365.')
                ->rules('required', 'integer', 'min:1', 'max:3650'),


            Boolean::make('Active', 'is_active')
                ->default(true),
        ];
    }

    /** A plan people paid for keeps their payments: turn it off instead. */
    public function authorizedToDelete(Request $request): bool
    {
        return ! PaymentModel::where('plan_id', $this->resource->getKey())->exists()
            && ! SubscriptionModel::where('plan_id', $this->resource->getKey())->exists();
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\ActiveStatus,
        ];
    }
}
