<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use Illuminate\Http\JsonResponse;

class ConfigController extends Controller
{
    public function index(): JsonResponse
    {
        $configs = Config::all(['key', 'value']);

        $data = [];

        foreach ($configs as $config) {
            // Keep the value as a string (so Flutter getGroup() still works for JSON rows)
            $data[$config->key] = $config->value;
        }

        return response()->json([
            'status' => true,
            'data'   => $data,
        ]);
    }
}
