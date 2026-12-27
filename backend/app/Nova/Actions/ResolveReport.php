<?php

namespace App\Nova\Actions;

use Illuminate\Support\Collection;
use Laravel\Nova\Actions\Action;
use Laravel\Nova\Actions\ActionResponse;
use Laravel\Nova\Fields\ActionFields;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Http\Requests\NovaRequest;

class ResolveReport extends Action
{
    public $name = 'Set status';

    public function handle(ActionFields $fields, Collection $models): ActionResponse
    {
        foreach ($models as $report) {
            $report->status = $fields->status;
            $report->save();
        }

        return Action::message('Updated ' . $models->count() . ' report(s).');
    }

    public function fields(NovaRequest $request): array
    {
        return [
            Select::make('Status')->options([
                'open'     => 'Open',
                'resolved' => 'Resolved',
            ])->default('resolved')->rules('required'),
        ];
    }
}