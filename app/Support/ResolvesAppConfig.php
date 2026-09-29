<?php

namespace App\Support;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

trait ResolvesAppConfig
{
    /**
     * Reads a configs row by key only.
     */
    protected function configValue(string $key, int $ttl = 600): ?string
    {
        $cacheKey = 'config:' . $key;

        return Cache::remember($cacheKey, $ttl, function () use ($key) {
            $value = DB::table('configs')
                ->where('key', $key)
                ->value('value');

            return $value !== null ? (string) $value : null;
        });
    }

    /**
     * Returns the config value decoded into an array.
     */
    protected function configPayload(string $key, int $ttl = 600): array
    {
        $raw = $this->configValue($key, $ttl);

        if ($raw === null) {
            return [];
        }

        $decoded = json_decode($raw, true);

        // Handle double-encoded JSON
        if (is_string($decoded)) {
            $decoded = json_decode($decoded, true);
        }

        if (!is_array($decoded)) {
            return [$key => $raw];
        }

        if (array_key_exists('value', $decoded) && !array_key_exists($key, $decoded)) {
            $decoded[$key] = $decoded['value'];
        }

        return $decoded;
    }

    /**
     * Truthiness helper.
     */
    protected function isTruthy(mixed $value): bool
    {
        if (is_bool($value)) {
            return $value;
        }

        if (is_int($value)) {
            return $value === 1;
        }

        return is_string($value)
            && in_array(strtolower(trim($value)), ['1', 'true', 'yes', 'on'], true);
    }

    protected function configInt(string $key, int $default, int $ttl = 600): int
    {
        $value = $this->configValue($key, $ttl);

        return is_numeric($value) ? (int) $value : $default;
    }
}
