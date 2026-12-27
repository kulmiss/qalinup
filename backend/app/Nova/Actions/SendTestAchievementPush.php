<?php

namespace App\Nova\Actions;

use App\Models\Achievement;
use App\Models\DeviceToken;
use App\Models\UserNotification;
use App\Services\PushService;
use App\Support\UserLocale;
use Illuminate\Support\Collection;
use Laravel\Nova\Actions\Action;
use Laravel\Nova\Actions\ActionResponse;
use Laravel\Nova\Fields\ActionFields;
use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Http\Requests\NovaRequest;

/**
 * TEST ONLY: sends the "🏆 Achievement unlocked" push (same text as a
 * real unlock) to the selected users' phones, and adds the in-app
 * notification. It does NOT really unlock the badge.
 */
class SendTestAchievementPush extends Action
{
    public $name = 'Send test achievement push';

    public $confirmButtonText = 'Send';

    public function handle(ActionFields $fields, Collection $models): ActionResponse
    {
        $achievement = Achievement::find($fields->achievement_id);
        if (!$achievement) {
            return Action::danger('Pick an achievement.');
        }

        $push = app(PushService::class);
        $sent = 0;
        $noPhone = 0;

        foreach ($models as $user) {
            if ($fields->in_app) {
                UserNotification::create([
                    'user_id'        => $user->id,
                    'actor_id'       => null,
                    'type'           => 'achievement',
                    'achievement_id' => $achievement->id,
                ]);
            }

            if (!DeviceToken::where('user_id', $user->id)->exists()) {
                $noPhone++;
                continue;
            }

            // Same language the real push would use.
            UserLocale::run($user, fn () => $push->toUser(
                $user->id,
                __('push.achievement_one', ['title' => $achievement->title]),
                "{$achievement->icon} {$achievement->description}",
                ['type' => 'achievement', 'key' => $achievement->key],
            ));
            $sent++;
        }

        $message = "Push sent to {$sent} user(s): {$achievement->title}.";
        if ($noPhone) {
            $message .= " {$noPhone} user(s) have no phone registered (open the app once while logged in).";
        }

        return $sent ? Action::message($message) : Action::danger($message);
    }

    public function fields(NovaRequest $request): array
    {
        return [
            Select::make('Achievement', 'achievement_id')
                ->options(
                    Achievement::orderBy('position')
                        ->get(['id', 'icon', 'title'])
                        ->mapWithKeys(fn ($a) => [$a->id => "{$a->icon} {$a->title}"])
                        ->all()
                )
                ->searchable()
                ->rules('required'),

            Boolean::make('Also add to in-app notifications', 'in_app')
                ->default(true),
        ];
    }
}
