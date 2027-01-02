<?php

namespace App\Support;

use Closure;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

/**
 * For "find the row, else make it" work. The app sends a request again when
 * the answer is slow, so two copies can run at the same moment: both find
 * nothing, both insert, and the second one hits the unique index.
 */
class Race
{
    private const TRIES = 3;

    /**
     * Runs $work in a transaction. When another request made the same row
     * first, $work runs again and finds that row. Deadlocks are retried too,
     * so $work must not keep anything from an earlier try.
     */
    public static function run(Closure $work): mixed
    {
        for ($try = 1; ; $try++) {
            try {
                return DB::transaction($work, 5);
            } catch (UniqueConstraintViolationException $e) {
                if ($try === self::TRIES) {
                    throw $e;
                }
            }
        }
    }
}
