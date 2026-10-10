<?php

namespace App\Nova\Metrics;

/** Cards are cached for 5 minutes so Nova pages open fast. */
trait CachesForFiveMinutes
{
    public function cacheFor()
    {
        return now()->addMinutes(5);
    }
}
