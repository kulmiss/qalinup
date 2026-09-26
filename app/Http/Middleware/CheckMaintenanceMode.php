<?php

namespace App\Http\Middleware;

use App\Support\ResolvesAppConfig;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Symfony\Component\HttpFoundation\Response;

class CheckMaintenanceMode
{
    use ResolvesAppConfig;

    private const TTL = 60;
    private const MAINTENANCE_KEY = 'maintenance';

    public function handle(Request $request, Closure $next): Response
    {
        try {
            $config  = $this->configPayload(self::MAINTENANCE_KEY, self::TTL);
            $enabled = $this->isTruthy($config['enabled'] ?? false);

            if ($enabled) {
                return response()->json([
                    'status'      => false,
                    'maintenance' => true,
                    'title'       => $config['title'] ?? 'Under Maintenance',
                    'message'     => $config['message'] ?? 'The app is currently under maintenance. Please try again later.',
                ], 503);
            }
        } catch (\Throwable $e) {
            Log::error('CheckMaintenanceMode Middleware Error: ' . $e->getMessage());
        }

        return $next($request);
    }
}
