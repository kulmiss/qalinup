<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class VerifyApiKey
{
    public function handle(Request $request, Closure $next)
    {
        $apiKey = $request->header('X-API-KEY');
        $expectedApiKey = config('api.key');

        // 1. Missing API key
        if (!$apiKey) {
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