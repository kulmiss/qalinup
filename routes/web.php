<?php

use App\Http\Controllers\PostShareController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\UserShareController;
use App\Http\Controllers\SetShareController;

// Landing page
Route::view('/', 'landing');

// Shared post links
Route::get('/p/{id}', [PostShareController::class, 'show'])
    ->whereNumber('id')
    ->name('post.share');

// Shared profile links
Route::get('/u/{id}', [UserShareController::class, 'show'])
    ->whereNumber('id')
    ->name('user.share');

Route::get('/s/{id}', [SetShareController::class, 'show'])
    ->whereNumber('id')
    ->name('set.share');

// In-app pages (Settings → Help, Terms, Privacy)
Route::view('/faq', 'pages.faq');
Route::view('/terms', 'pages.terms');
Route::view('/privacy', 'pages.privacy');
Route::view('/delete-account', 'delete-account');


