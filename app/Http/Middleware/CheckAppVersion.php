<?php

namespace App\Http\Middleware;

use App\Support\ResolvesAppConfig;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Symfony\Component\HttpFoundation\Response;

class CheckAppVersion
{
    use ResolvesAppConfig;

    private const TTL = 600;
    private const UPDATE_KEY = 'app_update';

    public function handle(Request $request, Closure $next): Response
    {
        try {
            $clientVersion = $request->header('x-app-version');

            // 1. Force the header
            if ($clientVersion === null || trim((string) $clientVersion) === '') {
                return response()->json([
                    'status'          => false,
                    'message'         => 'The x-app-version header is required.',
                    'update_required' => false,
                ], 400);
            }

            $clientVersion = trim((string) $clientVersion);

            // 2. Load config
            $config     = $this->configPayload(self::UPDATE_KEY, self::TTL);
            $minVersion = $config['minimum_version'] ?? null;

            // 3. Force update if outdated
            if ($minVersion && $this->isOutdated($clientVersion, (string) $minVersion)) {
                return response()->json([
                    'status'          => false,
                    'update_required' => true,
                    // "update_title_so" / "update_message_so" are used for Somali users.
                    'title'           => $this->text($config, 'update_title') ?? 'Update Required',
                    'message'         => $this->text($config, 'update_message') ?? 'A newer version of the app is available.',
                    'minimum_version' => (string) $minVersion,
                    'force_update'    => true,
                ], 426)->header('X-Update-Required', '1');
            }
        } catch (\Throwable $e) {
            Log::error('CheckAppVersion Middleware Error: ' . $e->getMessage());
        }

        // Client is up to date → continue and inject update_required: false
        $response = $next($request);

        $response->headers->set('X-Update-Required', '0');

        // Always add update_required to JSON responses
        if ($response instanceof JsonResponse) {
            $data = $response->getData(true);

            if (is_array($data)) {
                $data['update_required'] = false;
                $response->setData($data);
            }
        }

        return $response;
    }

    /** $config[$key] in the request's language ("{$key}_so" for Somali), else English. */
    private function text(array $config, string $key): ?string
    {
        $local = $config[$key . '_' . app()->getLocale()] ?? null;

        return filled($local) ? (string) $local : ($config[$key] ?? null);
    }

    private function isOutdated(string $clientVersion, string $minVersion): bool
    {
        $clientVersion = trim($clientVersion);
        $minVersion    = trim($minVersion);

        if (ctype_digit($clientVersion) && ctype_digit($minVersion)) {
            return (int) $clientVersion < (int) $minVersion;
        }

        return version_compare($clientVersion, $minVersion, '<');
    }
}
