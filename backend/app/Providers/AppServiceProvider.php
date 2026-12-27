<?php

namespace App\Providers;

use App\Models\Config;
use Illuminate\Auth\EloquentUserProvider;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Facades\View;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot()
    {
        if (config('app.env') === 'production') {
            URL::forceScheme('https');
        }

        // The "admins" provider in config/auth.php: users with is_admin only.
        Auth::provider('admins', fn ($app, array $config) => (new EloquentUserProvider($app['hash'], $config['model']))
            ->withQuery(fn ($query) => $query->where('is_admin', true)));

        // $appName in every web page, from the configs table.
        View::composer('*', fn($view) => $view->with('appName', Config::appName()));
    }
}
