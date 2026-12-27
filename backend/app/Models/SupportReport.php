<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Arr;

/**
 * A problem report a user chose to send from the app, with the
 * diagnostics they agreed to attach.
 */
class SupportReport extends Model
{
    protected $fillable = [
        'user_id',
        'note',
        'report',
        'app_version',
        'platform',
        'model',
        'status',
        'country',
    ];

    protected function casts(): array
    {
        return [
            'report' => 'array',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** One value from the report by dot path, e.g. report('state.battery.level'). */
    public function report(string $key, mixed $default = null): mixed
    {
        return Arr::get($this->report ?? [], $key, $default);
    }

    /** The recent log lines, for display. */
    public function getLogsAttribute(): string
    {
        return (string) Arr::get($this->report ?? [], 'logs', '');
    }
}