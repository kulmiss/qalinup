<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Support\Facades\Route;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php', // <--- Add this line here!
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
        then: fn () => Route::middleware(\App\Http\Middleware\SetUserLocale::class)
            ->group(__DIR__.'/../routes/site.php'),
    )
    ->withMiddleware(function (Middleware $middleware) {
        // Security headers on every answer, error pages included.
        $middleware->append(\App\Http\Middleware\SecurityHeaders::class);

        $middleware->alias([
            'verifyApiKey' => \App\Http\Middleware\VerifyApiKey::class,
            'maintenance'    => \App\Http\Middleware\CheckMaintenanceMode::class,  
            // 'maintenance' => \App\Http\Middleware\CheckDatabaseMaintenanceMode::class,
            'checkVersion' => \App\Http\Middleware\CheckAppVersion::class,
            // 'validateApp' => \App\Http\Middleware\ValidateApp::class,
            // 'firebase.or.sanctum' => \App\Http\Middleware\VerifyFirebaseServiceSecret::class,
        ]);

        // App language (X-App-Locale header, or ?lang=so) for the API
        // and the in-app web pages (terms, privacy, FAQ...).
        $middleware->api(append: [
            \App\Http\Middleware\SetUserLocale::class,
        ]);
        // Gmail's one-click unsubscribe POSTs without a CSRF token
        // (the link itself is signed).
        $middleware->validateCsrfTokens(except: ['email/unsubscribe/*']);

        $middleware->web(append: [
            \App\Http\Middleware\SetUserLocale::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions) {
        //
    })->create();