<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Storage;

use Illuminate\Filesystem\FilesystemAdapter;

class SponsoredAd extends Model
{
    protected $fillable = [
        'advertiser',
        'logo',
        'title',
        'title_so',
        'body',
        'body_so',
        'image',
        'cta_label',
        'cta_label_so',
        'url',
        'active',
        'priority',
        'starts_at',
        'ends_at',
    ];

    protected $casts = [
        'active' => 'boolean',
        'priority' => 'integer',
        'starts_at' => 'datetime',
        'ends_at' => 'datetime',
        'impressions' => 'integer',
        'clicks' => 'integer',
    ];

    /** Active and inside its schedule. */
    public function scopeLive(Builder $query): Builder
    {
        $now = now();

        return $query->where('active', true)
            ->where(fn($q) => $q->whereNull('starts_at')->orWhere('starts_at', '<=', $now))
            ->where(fn($q) => $q->whereNull('ends_at')->orWhere('ends_at', '>=', $now));
    }

    /** Ads for the home feed: higher priority first, random within a priority. */
    public static function forHome(int $limit = 5): Collection
    {
        return static::live()
            ->orderByDesc('priority')
            ->inRandomOrder()
            ->limit($limit)
            ->get()
            ->map->toApi()
            ->values();
    }

    /** Shape the Flutter SponsoredAd.fromJson expects. */
    public function toApi(): array
    {
        return [
            'id' => $this->id,
            'advertiser' => $this->advertiser,
            'logo_url' => $this->fileUrl($this->logo),
            'title' => $this->localized('title'),
            'body' => $this->localized('body'),
            'image_url' => $this->fileUrl($this->image),
            'cta_label' => $this->localized('cta_label'),
            'url' => $this->url,
        ];
    }

    /** The Somali text ("title_so"…) for Somali users when filled, else English. */
    private function localized(string $field): ?string
    {
        if (app()->getLocale() === 'so' && filled($this->{$field . '_so'})) {
            return $this->{$field . '_so'};
        }

        return $this->{$field};
    }

    public function getCtrAttribute(): float
    {
        return $this->impressions > 0
            ? round($this->clicks * 100 / $this->impressions, 2)
            : 0.0;
    }

    private function fileUrl(?string $path): ?string
    {
        if (! $path) {
            return null;
        }
        if (str_starts_with($path, 'http')) {
            return $path;
        }

        /** @var FilesystemAdapter $disk */
        $disk = Storage::disk('public');

        return $disk->url($path);
    }
}
