<?php

namespace App\Http\Middleware;

use App\Support\ResolvesAppConfig;
use Carbon\Carbon;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Symfony\Component\HttpFoundation\Response;

class CheckMaintenanceMode
{
    use ResolvesAppConfig;

    private const TTL = 60;
    private const MAINTENANCE_KEY = 'maintenance';

    /** Times typed in Nova without an offset are Somalia time. */
    private const LOCAL_TZ = 'Africa/Mogadishu';

    public function handle(Request $request, Closure $next): Response
    {
        try {
            $config  = $this->configPayload(self::MAINTENANCE_KEY, self::TTL);
            $enabled = $this->isTruthy($config['enabled'] ?? false);

            if ($enabled) {
                return response()->json([
                    'status'      => false,
                    'maintenance' => true,
                    // "title_so" / "message_so" in the config are used for Somali users.
                    'title'       => $this->text($config, 'title') ?? 'Under Maintenance',
                    'message'     => $this->text($config, 'message') ?? 'The app is currently under maintenance. Please try again later.',
                    // Optional end time, e.g. "2026-10-11 15:00". The app
                    // counts down to it. Sent as ISO 8601 with offset.
                    'until'       => $this->until($config['until'] ?? null),
                ], 503);
            }
        } catch (\Throwable $e) {
            Log::error('CheckMaintenanceMode Middleware Error: ' . $e->getMessage());
        }

        return $next($request);
    }

    /** $config[$key] in the request's language ("{$key}_so" for Somali), else English. */
    private function text(array $config, string $key): ?string
    {
        $local = $config[$key . '_' . app()->getLocale()] ?? null;

        return filled($local) ? (string) $local : ($config[$key] ?? null);
    }

    private function until(mixed $value): ?string
    {
        $value = trim((string) $value);
        if ($value === '') {
            return null;
        }

        try {
            return Carbon::parse($value, self::LOCAL_TZ)->toIso8601String();
        } catch (\Throwable) {
            Log::warning('Maintenance "until" is not a valid date', ['until' => $value]);
            return null;
        }
    }
}
