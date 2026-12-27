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
            $versionName = trim((string) $request->header('x-app-version-name'));
            if ($minVersion && $this->isOutdated($clientVersion, $versionName, (string) $minVersion)) {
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

    /**
     * minimum_version in Nova (configs: app_update) can be typed either way:
     *
     *   "366"     a build number -> compared with X-App-Version (the build,
     *             sent by every app version)
     *   "3.66.0"  a version name -> compared with X-App-Version-Name (sent
     *             since 3.67). Apps too old to send it are outdated.
     */
    private function isOutdated(string $build, string $versionName, string $minVersion): bool
    {
        $build      = trim($build);
        $minVersion = trim($minVersion);

        if (ctype_digit($minVersion)) {
            // Old apps that sent a version name here instead of a build:
            // not a number, so they can't be compared and must update.
            return !ctype_digit($build) || (int) $build < (int) $minVersion;
        }

        if ($versionName === '') {
            return true;
        }

        return version_compare($versionName, $minVersion, '<');
    }
}
