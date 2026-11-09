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
     */
    protected function setUpTraits()
    {
        if (config('database.default') !== 'sqlite' || config('database.connections.sqlite.database') !== ':memory:') {
            throw new \RuntimeException(
                'Tests must use the in-memory SQLite database, not ' . config('database.default')
                . '. Run `php artisan config:clear` and try again.'
            );
        }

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
