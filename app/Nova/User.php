<?php

namespace App\Nova;

use App\Http\Controllers\Api\OnboardingController;
use App\Nova\Actions\ResetOnboarding;
use Laravel\Nova\Auth\PasswordValidationRules;
use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\Gravatar;
use Laravel\Nova\Fields\HasMany;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Password;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Panel;

class User extends Resource
{
    use PasswordValidationRules;

    /**
     * The model the resource corresponds to.
     *
     * @var class-string<\App\Models\User>
     */
    public static $model = \App\Models\User::class;

    /**
     * The single value that should be used to represent the resource when being displayed.
     *
     * @var string
     */
    public static $title = 'name';

    /**
     * The columns that should be searched.
     *
     * @var array
     */
    public static $search = [
        'id',
        'name',
        'email',
    ];

    /** Labels for the onboarding answers. */
    public const LEVEL_LABELS = [
        'form1'      => 'Form 1',
        'form2'      => 'Form 2',
        'form3'      => 'Form 3',
        'form4'      => 'Form 4',
        'university' => 'University',
        'other'      => 'Something else',
    ];

    public const GOAL_LABELS = [
        'exam'   => 'Pass my exams',
        'learn'  => 'Learn new things',
        'revise' => 'Revise every day',
        'teach'  => 'Teach & share',
    ];

    /**
     * Get the fields displayed by the resource.
     *
     * @return array<int, \Laravel\Nova\Fields\Field|\Laravel\Nova\Panel|\Laravel\Nova\ResourceTool|\Illuminate\Http\Resources\MergeValue>
     */
    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            Gravatar::make()->maxWidth(50),

            Text::make('Name')
                ->sortable()
                ->rules('required', 'max:255'),

            Text::make('Email')
                ->sortable()
                ->rules('required', 'email', 'max:254')
                ->creationRules('unique:users,email')
                ->updateRules('unique:users,email,{{resourceId}}'),

            Password::make('Password')
                ->onlyOnForms()
                ->creationRules($this->passwordRules())
                ->updateRules($this->optionalPasswordRules()),

            // Premium
            Boolean::make('Premium', 'is_premium')
                ->exceptOnForms(),

            DateTime::make('Premium until')
                ->exceptOnForms()
                ->sortable(),

            DateTime::make('Last active', 'last_active_at')
                ->exceptOnForms()
                ->sortable(),

            DateTime::make('Joined', 'created_at')
                ->onlyOnIndex()
                ->sortable(),

            // Onboarding (quick look on the index)
            Boolean::make('Onboarded', fn () => $this->onboarded_at !== null)
                ->onlyOnIndex(),

            new Panel('Onboarding', $this->onboardingFields()),

            HasMany::make('Posts', 'posts', Post::class),
            HasMany::make('Study Sets', 'studySets', StudySet::class),
            HasMany::make('Subscriptions', 'subscriptions', Subscription::class),
            HasMany::make('Payments', 'payments', Payment::class),
        ];
    }

    /** Answers from the first-time walkthrough (read-only). */
    protected function onboardingFields(): array
    {
        return [
            Select::make('Level')
                ->options(self::LEVEL_LABELS)
                ->displayUsingLabels()
                ->exceptOnForms()
                ->sortable(),

            Select::make('Goal')
                ->options(self::GOAL_LABELS)
                ->displayUsingLabels()
                ->exceptOnForms()
                ->sortable(),

            Text::make('Interests', function () {
                $names = $this->interests()->pluck('name');

                return $names->isEmpty() ? '—' : $names->join(', ');
            })->onlyOnDetail(),

            DateTime::make('Onboarded at', 'onboarded_at')
                ->exceptOnForms()
                ->sortable(),
        ];
    }



    /**
     * Get the lenses available for the resource.
     *
     * @return array<int, \Laravel\Nova\Lenses\Lens>
     */
    public function lenses(NovaRequest $request): array
    {
        return [];
    }

    /**
     * Get the actions available for the resource.
     *
     * @return array<int, \Laravel\Nova\Actions\Action>
     */
    public function actions(NovaRequest $request): array
    {
        return [
            new ResetOnboarding,
            // Testing: "🏆 Achievement unlocked" push to this user's phone.
            new Actions\SendTestAchievementPush,
        ];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            new Metrics\NewUsers,
            new Metrics\ActiveUsers,
            new Metrics\PremiumUsers,
            (new Metrics\UsersPerDay)->width('2/3'),
            new Metrics\UsersByLevel,
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\PremiumStatus,
            new Filters\OnboardingStatus,
            new Filters\UserLevel,
            new Filters\LastActive,
            new Filters\UserRole,
            new Filters\CreatedFrom,
            new Filters\CreatedUntil,
        ];
    }
}
