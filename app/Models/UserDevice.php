<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Arr;

/**
 * A phone a user has opened Ilays on. Updated on every app launch.
 *
 * Common fields have their own columns (fast to filter and count).
 * Everything else lives in `meta`, e.g.:
 *
 *   $device->meta('display.refresh_rate')   // 120
 *   $device->meta('app.installer')          // com.android.vending
 *   $device->meta('device.security_patch')  // 2026-08-01
 *
 * Query it with JSON paths:
 *
 *   UserDevice::where('meta->app->push_permission', 'denied')->count();
 */
class UserDevice extends Model
{
    protected $fillable = [
        'user_id',
        'device_uid',
        'platform',
        'manufacturer',
        'model',
        'os_version',
        'sdk_int',
        'is_physical',
        'screen',
        'app_version',
        'build_number',
        'locale',
        'timezone',
        'utc_offset',
        'country',
        'meta',
        'first_seen_at',
        'last_seen_at',
    ];

    protected function casts(): array
    {
        return [
            'sdk_int'       => 'integer',
            'utc_offset'    => 'integer',
            'is_physical'   => 'boolean',
            'meta'          => 'array',
            'first_seen_at' => 'datetime',
            'last_seen_at'  => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** One value from meta by dot path, e.g. meta('display.pixel_ratio'). */
    public function meta(string $key, mixed $default = null): mixed
    {
        return Arr::get($this->meta ?? [], $key, $default);
    }

    /** "samsung SM-A165F" */
    public function getNameAttribute(): string
    {
        return trim(($this->manufacturer ?? '') . ' ' . ($this->model ?? '')) ?: 'Unknown device';
    }
}
