<?php

use App\Http\Controllers\PostShareController;
use Illuminate\Support\Facades\Route;

// Landing page
Route::view('/', 'landing');

// Shared post links
Route::get('/p/{id}', [PostShareController::class, 'show'])
    ->whereNumber('id')
    ->name('post.share');

// In-app pages (Settings → Help, Terms, Privacy)
Route::view('/faq', 'pages.faq');
Route::view('/terms', 'pages.terms');
Route::view('/privacy', 'pages.privacy');


Route::get('/.well-known/assetlinks.json', fn() => response()->json([[
    'relation' => ['delegate_permission/common.handle_all_urls'],
    'target' => [
        'namespace' => 'android_app',
        'package_name' => 'YOUR.APPLICATION.ID',
        'sha256_cert_fingerprints' => [
            'RELEASE:SHA256',
            'DEBUG:SHA256',
        ],
    ],
]]));
