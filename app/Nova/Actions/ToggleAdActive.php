<?php

namespace App\Nova\Actions;

use Illuminate\Support\Collection;
use Laravel\Nova\Actions\Action;
use Laravel\Nova\Actions\ActionResponse;
use Laravel\Nova\Fields\ActionFields;
use Laravel\Nova\Http\Requests\NovaRequest;

class ToggleAdActive extends Action
{
    public $name = 'Toggle active';

    public function handle(ActionFields $fields, Collection $models): ActionResponse
    {
        $on = 0;
        $off = 0;

        foreach ($models as $ad) {
            $ad->active = ! $ad->active;
            $ad->save();

            $ad->active ? $on++ : $off++;
        }

        return Action::message("Turned on: {$on}, turned off: {$off}.");
    }

    public function fields(NovaRequest $request): array
    {
        return [];
    }
}
