<?php

use App\Http\Controllers\AppOpenController;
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
Route::get('/p/{id}', [PostShareController::class, 'show'])
    ->whereNumber('id')
    ->name('post.share');

Route::get('/u/{id}', [UserShareController::class, 'show'])
    ->whereNumber('id')
    ->name('user.share');

Route::get('/s/{id}', [SetShareController::class, 'show'])
    ->whereNumber('id')
    ->name('set.share');

// Preview pictures for those links (og:image)
Route::get('/og/app.jpg', [ShareImageController::class, 'app'])->name('og.app');
Route::get('/og/{type}/{id}.jpg', [ShareImageController::class, 'show'])
    ->whereIn('type', ['set', 'post', 'user'])
    ->whereNumber('id')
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
    ->middleware(['signed', 'throttle:30,1'])
    ->name('email.unsubscribe');

// Button in emails: opens the app (Android App Link), else Google Play.
Route::get('/open/{target?}', AppOpenController::class)
    ->where('target', '[a-z]+')
    ->name('app.open');
