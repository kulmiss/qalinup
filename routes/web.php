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
Route::view('/delete-account', 'delete-account');

Route::get('/.well-known/assetlinks.json', fn() => response()->json([[
    'relation' => ['delegate_permission/common.handle_all_urls'],
    'target' => [
        'namespace' => 'android_app',
        'package_name' => 'com.kulmis.ilays',
        'sha256_cert_fingerprints' => [
            'A5:B5:F4:F9:06:57:51:E1:06:F8:81:12:6D:F9:81:70:79:48:71:26:A7:7C:34:49:39:03:7D:A1:B0:7D:72:40',
            'F0:C7:E8:FE:5A:D6:D7:7F:82:86:23:A0:CB:53:8D:02:54:F1:3B:18:AD:70:FF:BB:AF:AE:D0:07:FE:58:A1:68',
        ],
    ],
]]));
