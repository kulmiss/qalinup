<?php

use Illuminate\Support\Facades\Route;

// Route::get('/', function () {
//     return view('welcome');
// });


use App\Http\Controllers\PostShareController;

Route::get('/p/{id}', [PostShareController::class, 'show'])
    ->whereNumber('id')
    ->name('post.share');