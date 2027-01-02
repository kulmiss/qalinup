<?php

namespace App\Providers;

use App\Models\Config;
use App\Support\SteadyDatabaseStore;
use Illuminate\Auth\EloquentUserProvider;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Cache;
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
        // The normal database cache, plus "try again" after a deadlock.
        $this->app->booting(fn () => Cache::extend('database', function ($app, array $config) {
            $store = new SteadyDatabaseStore(
                $app['db']->connection($config['connection'] ?? null),
                $config['table'],
                $config['prefix'] ?? $app['config']['cache.prefix'],
                $config['lock_table'] ?? 'cache_locks',
                $config['lock_lottery'] ?? [2, 100],
                $config['lock_timeout'] ?? 86400,
                $app['config']['cache.serializable_classes'] ?? null,
            );

            return Cache::repository($store->setLockConnection(
                $app['db']->connection($config['lock_connection'] ?? $config['connection'] ?? null)
            ), $config);
        }));
    }

    /**
     * Bootstrap any application services.
     */
    public function boot()
    {
        // Every deploy runs `php artisan optimize:clear`: new code, new pages.
        $this->optimizes(clear: 'pages:clear', key: 'website pages');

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
