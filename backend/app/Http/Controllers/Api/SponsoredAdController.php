<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\SponsoredAd;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Cache;

class SponsoredAdController extends Controller
{
    /** POST /api/v1/ads/{ad}/impression */
    public function impression(Request $request, SponsoredAd $ad): Response
    {
        // Count each user at most once per ad per hour.
        if ($this->firstTime('impression', $ad, $request->user()->id, 3600)) {
            $ad->increment('impressions');
        }

        return response()->noContent();
    }

    /** POST /api/v1/ads/{ad}/click */
    public function click(Request $request, SponsoredAd $ad): Response
    {
        // Ignore double taps within a minute.
        if ($this->firstTime('click', $ad, $request->user()->id, 60)) {
            $ad->increment('clicks');
        }

        return response()->noContent();
    }

    private function firstTime(string $event, SponsoredAd $ad, int $userId, int $seconds): bool
    {
        return Cache::add("ad:{$event}:{$ad->id}:{$userId}", true, $seconds);
    }
}
