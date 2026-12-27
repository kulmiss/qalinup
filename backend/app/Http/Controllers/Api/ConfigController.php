<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;

class ConfigController extends Controller
{
    /**
     * All app configs as key => value. Cached for an hour; saving or
     * deleting a config in Nova clears 'configs:all' (see Config model).
     */
    public function index(): JsonResponse
    {
        $data = Cache::remember('configs:all', 3600, function () {
            // Keep values as strings (Flutter getGroup() parses JSON rows).
            return Config::pluck('value', 'key')->all();
        });

        return response()->json([
            'status' => true,
            'data'   => $data,
        ]);
    }
}
