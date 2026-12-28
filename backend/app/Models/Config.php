<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use App\Support\ReadyPages;

class Config extends Model
{
    use HasFactory;

    private const CACHE_TTL = 3600;

    protected $table = 'configs';

    protected $fillable = [
        'key',
        'value',
        'description',
    ];

    protected $casts = [
        'value'      => 'string',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    protected static function booted()
    {
        // Fires on both create and update
        static::saved(function (self $config) {
            self::flushCacheFor($config);

            Log::info("Config saved [{$config->key}] → {$config->value}");
        });

        static::deleted(function (self $config) {
            self::flushCacheFor($config);

            Log::warning("Config deleted [{$config->key}]");
        });
    }

    /**
     * Clear every possible cache key used by the trait / middleware / model.
     * Also clears broader "all configs" style keys just in case.
     */
    private static function flushCacheFor(self $config): void
    {
        $key = $config->key;

        // The website shows the app's name, the WhatsApp number and limits.
        ReadyPages::clear();

        // This process's memory of it.
        unset(self::$memo[$key]);

        // Specific key caches
        Cache::forget('config:' . $key);
        Cache::forget('config:global:' . $key);
        Cache::forget($key . '_global');
        Cache::forget('config.' . $key);
        Cache::forget($key);

        // Broader / list-style caches (in case you cache the whole table)
        Cache::forget('configs:all');
        Cache::forget('config:all');
        Cache::forget('configs');
    }

    private static function cacheKey(string $key): string
    {
        return 'config:global:' . $key;
    }

    /**
     * Values already read in this PHP process: [key => [value, expires]].
     * One page can ask for the same setting hundreds of times (e.g. every
     * badge title asks for the app name); each ask used to be a cache
     * lookup, which is a database query with the database cache store.
     * Kept for a few seconds only, so long-running workers see changes.
     */
    private static array $memo = [];

    private const MEMO_SECONDS = 5;

    /** Forget everything remembered in this process (tests, workers). */
    public static function flushMemo(): void
    {
        self::$memo = [];
    }

    public static function get(string $key, mixed $default = null): mixed
    {
        $hit = self::$memo[$key] ?? null;
        if ($hit && $hit[1] > microtime(true)) {
            return $hit[0] === '__missing__' ? $default : $hit[0];
        }

        $cached = Cache::remember(
            self::cacheKey($key),
            self::CACHE_TTL,
            function () use ($key) {
                $value = static::where('key', $key)->value('value');
                return $value ?? '__missing__';
            }
        );

        self::$memo[$key] = [$cached, microtime(true) + self::MEMO_SECONDS];

        return $cached === '__missing__' ? $default : $cached;
    }

    /**
     * The app's name, from the "app_name" config row (edit it in Nova).
     * Falls back to APP_NAME in .env.
     */
    public static function appName(): string
    {
        $name = trim((string) rescue(fn() => self::get('app_name'), null, false));

        return $name !== '' ? $name : (string) config('app.name');
    }

    public static function getInt(string $key, int $default = 0): int
    {
        $value = self::get($key);
        return $value !== null ? (int) $value : $default;
    }

    public static function getBool(string $key, bool $default = false): bool
    {
        $value = self::get($key);
        if ($value === null) {
            return $default;
        }
        return filter_var($value, FILTER_VALIDATE_BOOLEAN);
    }

    public static function getJson(string $key, array $default = []): array
    {
        $value = self::get($key);
        if ($value === null) {
            return $default;
        }

        $decoded = json_decode($value, true);
        if (!is_array($decoded)) {
            Log::warning('[CONFIG] Value is not valid JSON.', ['key' => $key]);
            return $default;
        }

        return $decoded;
    }
}
