<?php

namespace App\Nova;

use App\Http\Controllers\Api\OnboardingController;
use App\Nova\Actions\ResetOnboarding;
use Laravel\Nova\Auth\PasswordValidationRules;
use Laravel\Nova\Fields\BelongsToMany;
use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\HasMany;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Password;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\Textarea;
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
        'phone',
        'uid',
    ];

    /** Labels for the onboarding answers. */
    public const LEVEL_LABELS = [
        'grade8'     => 'Grade 8',
        'grade9_10'  => 'Grade 9-10',
        'grade11_12' => 'Grade 11-12',
        'university' => 'University',
        'other'      => 'Something else',
    ];

    /** Countries from the "countries" config row. */
    public static function countryLabels(): array
    {
        return \App\Http\Controllers\Api\OnboardingController::countries();
    }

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

            // Picture: shown as an image, edited as a URL.
            Text::make('Photo', fn () => $this->photo
                ? '<img src="' . e($this->photo) . '" style="width:36px;height:36px;border-radius:50%;object-fit:cover">'
                : '—')
                ->asHtml()
                ->exceptOnForms(),

            Text::make('Photo URL', 'photo')
                ->onlyOnForms()
                ->nullable()
                ->rules('nullable', 'url', 'max:2048')
                ->help('Full image link (https://…). Leave empty for no picture.'),

            Text::make('Name')
                ->sortable()
                ->rules('required', 'max:255'),

            Text::make('Email')
                ->sortable()
                ->rules('required', 'email', 'max:254')
                ->creationRules('unique:users,email')
                ->updateRules('unique:users,email,{{resourceId}}'),

            Text::make('Phone')
                ->sortable()
                ->nullable()
                ->rules('nullable', 'regex:/^[679]\d{8}$/')
                ->creationRules('unique:users,phone')
                ->updateRules('unique:users,phone,{{resourceId}}')
                ->help('Payment number, 9 digits without +252 (e.g. 615123456). Clear it to let the user enter a new one.'),

            Textarea::make('Bio', 'description')
                ->nullable()
                ->rules('nullable', 'max:500')
                ->alwaysShow(),

            Text::make('Status')
                ->sortable()
                ->default('active')
                ->rules('required', 'max:32')
                ->hideFromIndex(),

            Boolean::make('Admin', 'is_admin')
                ->sortable()
                ->help('Admins can log in to this panel and are hidden from the app (feed, search, profiles).'),

            Password::make('Password')
                ->onlyOnForms()
                ->creationRules($this->passwordRules())
                ->updateRules($this->optionalPasswordRules())
                ->help('Only needed for admins (Nova login). App users sign in with Google.'),

            Text::make('Google UID', 'uid')
                ->hideFromIndex()
                ->nullable()
                ->rules('nullable', 'max:128')
                ->creationRules('unique:users,uid')
                ->updateRules('unique:users,uid,{{resourceId}}')
                ->help('Firebase account id. Changing it breaks this person\'s Google sign-in.'),

            // Premium
            Boolean::make('Premium', 'is_premium')
                ->exceptOnForms(),

            DateTime::make('Premium until')
                ->nullable()
                ->sortable()
                ->rules(self::dateRules())
                ->help('Plus ends at this time. Empty = no Plus. Adding a subscription recalculates it.'),

            DateTime::make('Name changed at', 'name_changed_at')
                ->nullable()
                ->hideFromIndex()
                ->rules(self::dateRules())
                ->help('Empty = the user can change their name once more in the app.'),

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

            // Topics picked in the walkthrough (attach / detach here).
            BelongsToMany::make('Interests', 'interests', Topic::class),

            HasMany::make('Posts', 'posts', Post::class),
            HasMany::make('Study Sets', 'studySets', StudySet::class),
            HasMany::make('Subscriptions', 'subscriptions', Subscription::class),
            HasMany::make('Payments', 'payments', Payment::class),
        ];
    }

    /** Answers from the first-time walkthrough (editable). */
    protected function onboardingFields(): array
    {
        return [
            Select::make('Level')
                ->options(self::LEVEL_LABELS)
                ->displayUsingLabels()
                ->nullable()
                ->sortable(),

            Select::make('Country')
                ->options(self::countryLabels())
                ->displayUsingLabels()
                ->nullable()
                ->sortable(),

            Select::make('Goal')
                ->options(self::GOAL_LABELS)
                ->displayUsingLabels()
                ->nullable()
                ->sortable(),

            DateTime::make('Onboarded at', 'onboarded_at')
                ->nullable()
                ->sortable()
                ->rules(self::dateRules())
                ->help('Empty = the user sees the welcome walkthrough again.'),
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
            new Filters\UserCountry,
            new Filters\LastActive,
            new Filters\UserRole,
            new Filters\CreatedFrom,
            new Filters\CreatedUntil,
        ];
    }
}
