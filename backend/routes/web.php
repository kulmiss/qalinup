<?php

use App\Http\Controllers\EmailUnsubscribeController;
use Illuminate\Support\Facades\Route;

// The website's pages and shared links are in site.php.

// "Unsubscribe" link in reminder emails (signed, so it can't be guessed).
Route::match(['get', 'post'], '/email/unsubscribe/{user}', EmailUnsubscribeController::class)
    ->whereNumber('user')
    ->middleware(['signed', 'throttle:30,1,unsubscribe'])
    ->name('email.unsubscribe');
