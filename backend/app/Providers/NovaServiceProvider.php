<?php

namespace App\Providers;

use App\Models\Report;
use App\Models\SupportReport;
use App\Models\User;
use App\Nova;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\RateLimiter;
use Laravel\Fortify\Features;
use Laravel\Nova\Menu\MenuItem;
use Laravel\Nova\Menu\MenuSection;
use Laravel\Nova\Nova as NovaApp;
use Laravel\Nova\NovaApplicationServiceProvider;

class NovaServiceProvider extends NovaApplicationServiceProvider
{
    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Wrong two-factor codes: 5 a minute per admin, whatever the address.
        // Set before parent::boot(), which builds the routes.
        RateLimiter::for('two-factor', fn (Request $request) => Limit::perMinute(5)
            ->by('2fa|' . ($request->session()->get('login.id') ?: $request->ip())));
        config(['fortify.limiters.two-factor' => 'two-factor']);

        parent::boot();

        NovaApp::footer(function ($request) {
            return '
        <footer class="py-4 px-6">
            <p class="text-center text-sm leading-5 text-gray-500">
                © ' . now()->year . ' Kulmiss. All rights reserved.❤️
            </p>
        </footer>
    ';
        });

        $this->sidebar();
    }

    /**
     * Sidebar: resources grouped by what they're for. Badges show how
     * many reports are waiting.
     */
    protected function sidebar(): void
    {
        NovaApp::mainMenu(fn (Request $request) => [
            MenuSection::dashboard(Nova\Dashboards\Main::class)->icon('chart-bar'),

            MenuSection::make('Users', [
                MenuItem::resource(Nova\User::class),
                MenuItem::filter('Premium users', Nova\User::class, Nova\Filters\PremiumStatus::class, 'premium'),
                MenuItem::filter('Active this week', Nova\User::class, Nova\Filters\LastActive::class, '7'),
            ])->icon('users')->collapsable(),

            MenuSection::make('Content', [
                MenuItem::resource(Nova\StudySet::class),
                MenuItem::resource(Nova\Flashcard::class),
                MenuItem::resource(Nova\StudyClass::class),
                MenuItem::resource(Nova\Post::class),
                MenuItem::resource(Nova\Topic::class),
            ])->icon('book-open')->collapsable(),

            MenuSection::make('Moderation', [
                MenuItem::resource(Nova\Report::class)
                    ->withBadgeIf(fn () => (string) Report::where('status', 'pending')->count(), 'danger',
                        fn () => Report::where('status', 'pending')->exists()),
                MenuItem::resource(Nova\SupportReport::class)
                    ->withBadgeIf(fn () => (string) SupportReport::where('status', 'open')->count(), 'warning',
                        fn () => SupportReport::where('status', 'open')->exists()),
            ])->icon('shield-exclamation')->collapsable(),

            MenuSection::make(\App\Models\Config::appName() . ' Plus', [
                MenuItem::resource(Nova\Plan::class),
                MenuItem::resource(Nova\Subscription::class),
                MenuItem::resource(Nova\Payment::class),
                MenuItem::filter('Failed payments', Nova\Payment::class, Nova\Filters\PaymentStatus::class, 'failed'),
            ])->icon('credit-card')->collapsable(),

            MenuSection::make('Engagement', [
                MenuItem::resource(Nova\Achievement::class),
                MenuItem::resource(Nova\SponsoredAd::class),
            ])->icon('sparkles')->collapsable(),

            MenuSection::make('Settings', [
                MenuItem::resource(Nova\Config::class),
            ])->icon('cog')->collapsable(),
        ]);
    }

    /**
     * Register the configurations for Laravel Fortify.
     */
    protected function fortify(): void
    {
        NovaApp::fortify()
            ->features([
                Features::updatePasswords(),
                // Features::emailVerification(),
                // Two-factor login for Nova admins (authenticator app codes).
                // Each admin turns it on in Nova: avatar menu -> User Security.
                Features::twoFactorAuthentication(['confirm' => true, 'confirmPassword' => true]),
            ])
            ->register();

        \Laravel\Fortify\Fortify::authenticateUsing(function ($request) {
            $user = \App\Models\User::where('email', $request->email)->first();

            if (
                $user &&
                \Illuminate\Support\Facades\Hash::check($request->password, $user->password) &&
                (int) $user->is_admin === 1
            ) {
                return $user;
            }

            return null;
        });
    }

    /**
     * Register the Nova routes.
     */
    protected function routes(): void
    {
        NovaApp::routes()
            ->withAuthenticationRoutes(default: true)
            // Says the same for every email, so nobody can find out who has an account.
            ->withPasswordResetRoutes(['nova:auth', 'throttle:10,1,nova-reset'], preventsEmailEnumeration: true)
            ->withoutEmailVerificationRoutes()
            ->register();
    }

    /**
     * Register the Nova gate.
     *
     * This gate determines who can access Nova in non-local environments.
     */
    protected function gate(): void
    {
        Gate::define('viewNova', function (User $user) {
            return (int) $user->is_admin === 1;
        });
    }

    /**
     * Get the dashboards that should be listed in the Nova sidebar.
     *
     * @return array<int, \Laravel\Nova\Dashboard>
     */
    protected function dashboards(): array
    {
        return [
            new Nova\Dashboards\Main,
        ];
    }

    /**
     * Get the tools that should be listed in the Nova sidebar.
     *
     * @return array<int, \Laravel\Nova\Tool>
     */
    public function tools(): array
    {
        return [];
    }

    /**
     * Register any application services.
     */
    public function register(): void
    {
        parent::register();

        //
    }
}
