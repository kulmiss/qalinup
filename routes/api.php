<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\CollectionController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PostController;
use App\Http\Controllers\Api\SearchController;
use App\Http\Controllers\Api\FeedController;
use App\Http\Controllers\Api\UserController;
use App\Http\Controllers\Api\ConfigController;
use App\Http\Controllers\Api\StudySetController;

Route::prefix('v1')->group(function () {

    Route::middleware(['verifyApiKey'])->group(function () {
        Route::get('/config', [ConfigController::class, 'index']);
    });

    Route::middleware(['verifyApiKey', 'checkVersion', 'maintenance'])->group(function () {
        Route::post('/auth/login', [AuthController::class, 'registerOrLogin']);
    });

    Route::middleware(['verifyApiKey', 'checkVersion', 'maintenance', 'auth:sanctum'])->group(function () {
        Route::get('/user/me', [UserController::class, 'me']);

        Route::get('/search', [SearchController::class, 'index']);

        Route::get('/collections', [CollectionController::class, 'index']);
        Route::post('/collections', [CollectionController::class, 'store']);
        Route::get('/collections/{id}', [CollectionController::class, 'show']);
        Route::get('/questions/{id}/quiz', [CollectionController::class, 'getQuizQuestion']);

        Route::get('/study-sets', [StudySetController::class, 'index']);
        Route::get('/study-sets/{id}', [StudySetController::class, 'show']);
        Route::post('/study-sets', [StudySetController::class, 'store']);
        Route::put('/study-sets/{id}', [StudySetController::class, 'update']);
        Route::delete('/study-sets/{id}', [StudySetController::class, 'destroy']);

        Route::get('/posts', [PostController::class, 'index']);
        Route::post('/posts', [PostController::class, 'store']);
        Route::post('/posts/{id}', [PostController::class, 'update']);
        Route::delete('/posts/{id}', [PostController::class, 'destroy']);

        Route::get('/home', [FeedController::class, 'home']);
        Route::get('/feed', [FeedController::class, 'index']);
        Route::get('/users/{id}', [FeedController::class, 'profile']);
        Route::get('/users/{id}/sets', [FeedController::class, 'sets']);
        Route::get('/users/{id}/posts', [FeedController::class, 'posts']);
    });
});
