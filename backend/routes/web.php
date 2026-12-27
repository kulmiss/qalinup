<?php

use App\Http\Controllers\AppOpenController;
use App\Http\Controllers\ClassShareController;
use App\Http\Controllers\EmailUnsubscribeController;
use App\Http\Controllers\PostShareController;
use App\Http\Controllers\SetShareController;
use App\Http\Controllers\ShareImageController;
use App\Http\Controllers\UserShareController;
use Illuminate\Support\Facades\Route;

// Landing page
Route::view('/', 'landing');

// Android App Links: proves the app owns this domain, so shared links
// open straight in the app. Served from the project's .well-known
// folder (the web root is /public, so Apache can't reach it directly).
Route::get('/.well-known/assetlinks.json', fn() => response()->file(
    base_path('.well-known/assetlinks.json'),
    ['Content-Type' => 'application/json', 'Cache-Control' => 'public, max-age=3600'],
));

// Shared links (open in the app when it's installed)
// /p/{share code} and /s/{share code}; old numeric links: public items only.
Route::get('/p/{key}', [PostShareController::class, 'show'])
    ->where('key', '[A-Za-z0-9]{1,16}')
    ->name('post.share');

Route::get('/u/{id}', [UserShareController::class, 'show'])
    ->whereNumber('id')
    ->name('user.share');

Route::get('/s/{key}', [SetShareController::class, 'show'])
    ->where('key', '[A-Za-z0-9]{1,16}')
    ->name('set.share');

// Invitation to a class. Never says if the code is right (no guessing here).
Route::get('/c/{code}', ClassShareController::class)
    ->where('code', '[A-Za-z0-9]{1,16}')
    ->name('class.share');

// Preview pictures for those links (og:image)
Route::get('/og/app.jpg', [ShareImageController::class, 'app'])->name('og.app');
Route::get('/og/{type}/{key}.jpg', [ShareImageController::class, 'show'])
    ->whereIn('type', ['set', 'post', 'user'])
    ->where('key', '[A-Za-z0-9]{1,16}')
    ->name('og.show');

// In-app pages (Settings → Help, About, Terms, Privacy).
// Somali (app in Somali, or ?lang=so) gets resources/views/pages/so/*.
foreach (['faq', 'about', 'terms', 'privacy', 'delete-account'] as $page) {
    Route::get("/{$page}", fn () => view(
        app()->getLocale() === 'so' && view()->exists("pages.so.{$page}") ? "pages.so.{$page}" : "pages.{$page}"
    ));
}

// "Unsubscribe" link in reminder emails (signed, so it can't be guessed).
Route::match(['get', 'post'], '/email/unsubscribe/{user}', EmailUnsubscribeController::class)
    ->whereNumber('user')
    ->middleware(['signed', 'throttle:30,1,unsubscribe'])
    ->name('email.unsubscribe');

// Button in emails: opens the app (Android App Link), else Google Play.
Route::get('/open/{target?}', AppOpenController::class)
    ->where('target', '[a-z]+')
    ->name('app.open');
