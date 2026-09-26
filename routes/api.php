<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\CollectionController;
use App\Http\Controllers\Api\ConfigController;

Route::prefix('v1')->group(function () {

    // Config endpoint – only needs API key (or can be public)
    Route::middleware(['verifyApiKey'])->group(function () {
        Route::get('/config', [ConfigController::class, 'index']);
    });

    // All other routes that should be blocked by version + maintenance
    Route::middleware(['verifyApiKey', 'checkVersion', 'maintenance'])->group(function () {
        Route::get('/collections', [CollectionController::class, 'index']);
        Route::post('/collections', [CollectionController::class, 'store']);
        Route::get('/collections/{id}', [CollectionController::class, 'show']);
        Route::get('/questions/{id}/quiz', [CollectionController::class, 'getQuizQuestion']);

        Route::get('/test', function () {
            return response()->json([
                'success' => true,
                'message' => 'Ilays API is up and running smoothly! 🚀',
                'timestamp' => now(),
            ]);
        });
    });
});