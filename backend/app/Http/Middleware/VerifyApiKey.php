<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class VerifyApiKey
{
    public function handle(Request $request, Closure $next)
    {
        $expectedApiKey = (string) config('api.key');

        // 0. Server not configured: fail closed, loudly.
        if ($expectedApiKey === '') {
            Log::critical('APP_API_KEY is not set in .env — API is blocked');

            return response()->json([
                'status' => false,
                'message' => 'Service unavailable',
            ], 503);
        }

        $apiKey = (string) $request->header('X-API-KEY', '');

        // 1. Missing API key
        if ($apiKey === '') {
            return response()->json([
                'status' => false,
                'message' => 'API key is missing'
            ], 401);
        }

        // 2. Invalid API key (secure compare)
        if (!hash_equals($expectedApiKey, $apiKey)) {
            Log::warning('Invalid API Key attempt', [
                'ip' => $request->ip(),
                'path' => $request->path(),
            ]);

            return response()->json([
                'status' => false,
                'message' => 'Unauthorized'
            ], 401);
        }

        return $next($request);
    }
}
