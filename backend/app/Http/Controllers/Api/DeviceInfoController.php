<?php

namespace App\Http\Controllers\Api;

use App\Services\EmailService;
use App\Http\Controllers\Controller;
use App\Models\UserDevice;
use App\Support\Race;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * POST /devices/info — the app's check-in on every launch.
 * Creates or updates one row per user per phone.
 */
class DeviceInfoController extends Controller
{
    /** Max size of the meta JSON, so a bad client can't fill the table. */
    private const META_MAX_BYTES = 16384; // 16 KB

    /** Max nesting depth of meta (groups -> values, lists). */
    private const META_MAX_DEPTH = 4;

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_uid'   => ['required', 'string', 'max:64'],
            'platform'     => ['nullable', 'string', 'max:16'],
            'manufacturer' => ['nullable', 'string', 'max:64'],
            'model'        => ['nullable', 'string', 'max:64'],
            'os_version'   => ['nullable', 'string', 'max:32'],
            'sdk_int'      => ['nullable', 'integer', 'min:0', 'max:1000'],
            'is_physical'  => ['nullable', 'boolean'],
            'screen'       => ['nullable', 'string', 'max:32'],
            'app_version'  => ['nullable', 'string', 'max:32'],
            'build_number' => ['nullable', 'string', 'max:16'],
            'locale'       => ['nullable', 'string', 'max:16'],
            'timezone'     => ['nullable', 'string', 'max:64'],
            'utc_offset'   => ['nullable', 'integer', 'between:-840,840'],
            'meta'         => ['nullable', 'array'],
        ]);

        $data['meta'] = $this->cleanMeta($data['meta'] ?? null);

        $user = $request->user();
        $now = now();

        Race::run(function () use ($request, $user, $data, $now) {
            $device = UserDevice::firstOrNew([
                'user_id'    => $user->id,
                'device_uid' => $data['device_uid'],
            ]);

            $device->fill($data);
            $device->country = $this->country($request) ?? $device->country;
            $device->first_seen_at ??= $now;
            $device->last_seen_at = $now;
            $device->save();
        });

        // Back after a long break: "welcome back" email (at most monthly).
        $wasAway = $user->last_active_at
            && $user->last_active_at->lte($now->copy()->subDays(EmailService::WELCOME_BACK_AFTER_DAYS));

        $user->forceFill(['last_active_at' => $now])->save();

        if ($wasAway) {
            dispatch(fn () => app(EmailService::class)->welcomeBack($user))->afterResponse();
        }

        return response()->json([
            'status'  => true,
            'message' => 'Device saved',
        ]);
    }

    /**
     * Keeps meta safe to store: scalars and short lists only, limited
     * depth, strings trimmed, and the whole thing under 16 KB.
     * Anything unexpected is dropped instead of failing the request.
     */
    private function cleanMeta(?array $meta, int $depth = 1): ?array
    {
        if ($meta === null || $depth > self::META_MAX_DEPTH) {
            return null;
        }

        $out = [];

        foreach (array_slice($meta, 0, 60, true) as $key => $value) {
            $key = is_int($key) ? $key : mb_substr((string) $key, 0, 40);

            if (is_array($value)) {
                $value = $this->cleanMeta($value, $depth + 1);
                if (! empty($value)) {
                    $out[$key] = $value;
                }
            } elseif (is_string($value)) {
                $out[$key] = mb_substr($value, 0, 255);
            } elseif (is_int($value) || is_float($value) || is_bool($value)) {
                $out[$key] = $value;
            }
        }

        if ($depth === 1 && strlen(json_encode($out)) > self::META_MAX_BYTES) {
            return null;
        }

        return $out ?: null;
    }

    /** Two-letter country from Cloudflare; null when not behind it. */
    private function country(Request $request): ?string
    {
        $code = strtoupper((string) $request->header('CF-IPCountry'));

        return preg_match('/^[A-Z]{2}$/', $code) && $code !== 'XX' ? $code : null;
    }
}
