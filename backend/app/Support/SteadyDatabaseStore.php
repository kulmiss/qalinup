<?php

namespace App\Support;

use Closure;
use Illuminate\Cache\DatabaseStore;
use Illuminate\Database\DeadlockException;
use Illuminate\Database\DetectsConcurrencyErrors;
use Illuminate\Database\QueryException;

/**
 * The database cache, which also counts requests for the "too many
 * requests" limits. When several requests of one user arrive together,
 * MySQL can stop one of them with a deadlock and ask to try again.
 * Laravel doesn't, so that request failed with a server error.
 */
class SteadyDatabaseStore extends DatabaseStore
{
    use DetectsConcurrencyErrors;

    private const TRIES = 5;

    public function add($key, $value, $seconds)
    {
        return $this->steady(fn () => parent::add($key, $value, $seconds));
    }

    public function putMany(array $values, $seconds)
    {
        return $this->steady(fn () => parent::putMany($values, $seconds));
    }

    protected function incrementOrDecrement($key, $value, Closure $callback)
    {
        return $this->steady(fn () => parent::incrementOrDecrement($key, $value, $callback));
    }

    protected function forgetMany(array $keys)
    {
        return $this->steady(fn () => parent::forgetMany($keys));
    }

    protected function forgetManyIfExpired(array $keys, bool $prefixed = false)
    {
        return $this->steady(fn () => parent::forgetManyIfExpired($keys, $prefixed));
    }

    private function steady(Closure $work): mixed
    {
        for ($try = 1; ; $try++) {
            try {
                return $work();
            } catch (QueryException|DeadlockException $e) {
                // Inside a transaction the deadlock undid all of it: only
                // the code that started it can try again.
                if ($try === self::TRIES
                    || $this->connection->transactionLevel() > 0
                    || ! $this->causedByConcurrencyError($e)) {
                    throw $e;
                }
            }
        }
    }
}
