<?php

namespace Tests;

use App\Models\User;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Laravel\Sanctum\Sanctum;

abstract class TestCase extends BaseTestCase
{
    /**
     * Runs after the app boots and BEFORE RefreshDatabase wipes the
     * database: never let that be your real one (e.g. after
     * `php artisan config:cache`, phpunit.xml's settings are ignored).
     * Allowed: in-memory SQLite, or a database whose name ends in _test
     * (CI uses MySQL `ilays_test`, like the live server).
     */
    protected function setUpTraits()
    {
        $connection = config('database.default');
        $database   = (string) config("database.connections.{$connection}.database");
        $safe = $database === ':memory:' || str_ends_with($database, '_test');

        if (! $safe) {
            throw new \RuntimeException(
                "Tests must use the in-memory SQLite database or a database named *_test, not '{$database}'. "
                . 'Run `php artisan config:clear` and try again.'
            );
        }

        // Settings remembered by a previous test must not leak into this one.
        \App\Models\Config::flushMemo();

        return parent::setUpTraits();
    }

    /** Headers every app request sends (API key, up-to-date version). */
    protected function appHeaders(array $extra = []): array
    {
        return [
            'X-API-KEY'          => config('api.key'),
            'X-App-Version'      => '99999',
            'X-App-Version-Name' => '99.0.0',
            'Accept'             => 'application/json',
        ] + $extra;
    }

    /** Requests as this signed-in app user. */
    protected function asAppUser(User $user): static
    {
        Sanctum::actingAs($user);

        return $this->withHeaders($this->appHeaders());
    }
}
