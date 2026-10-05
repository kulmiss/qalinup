<?php

namespace App\Nova;

use Illuminate\Http\Request;
use Laravel\Nova\Fields\Badge;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Http\Requests\NovaRequest;

class Payment extends Resource
{
    public static $model = \App\Models\Payment::class;

    public static $title = 'transaction_id';

    public static $search = ['id', 'phone', 'transaction_id', 'note'];

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            BelongsTo::make('User')->searchable(),

            BelongsTo::make('Plan'),

            Text::make('Phone'),

            Number::make('Amount')
                ->displayUsing(fn ($value) => '$' . number_format($value, 2))
                ->sortable(),

            Badge::make('Status')->map([
                'pending' => 'warning',
                'paid' => 'success',
                'failed' => 'danger',
            ]),

            // Why it failed ("Wrong PIN…", "Not enough balance…") or "Approved".
            Text::make('Note')
                ->displayUsing(fn ($value) => $value ? \Illuminate\Support\Str::limit($value, 40) : '—')
                ->onlyOnIndex(),

            Text::make('Note')->onlyOnDetail(),

            Text::make('Transaction ID')->onlyOnDetail(),

            DateTime::make('Date', 'created_at')->sortable(),
        ];
    }

    // Payments come from the app only.
    public static function authorizedToCreate(Request $request): bool
    {
        return false;
    }

    public function authorizedToUpdate(Request $request): bool
    {
        return false;
    }

    public function authorizedToDelete(Request $request): bool
    {
        return false;
    }
}