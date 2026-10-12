<?php

namespace App\Nova\Actions;

use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Laravel\Nova\Actions\Action;
use Laravel\Nova\Actions\ActionResponse;
use Laravel\Nova\Fields\ActionFields;
use Laravel\Nova\Http\Requests\NovaRequest;

class ResetOnboarding extends Action
{
    public $name = 'Reset onboarding';

    public $confirmText = 'The user will see the walkthrough again next time they open the app. Their answers and picked topics will be cleared.';

    public $confirmButtonText = 'Reset';

    public function handle(ActionFields $fields, Collection $models): ActionResponse
    {
        DB::transaction(function () use ($models) {
            foreach ($models as $user) {
                $user->forceFill([
                    'level'        => null,
                    'goal'         => null,
                    'country'      => null,
                    'onboarded_at' => null,
                ])->save();

                $user->interests()->detach();
            }
        });

        return Action::message('Onboarding reset for ' . $models->count() . ' user(s).');
    }

    public function fields(NovaRequest $request): array
    {
        return [];
    }
}