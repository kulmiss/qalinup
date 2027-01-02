<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

class RateLimitTest extends TestCase
{
    use RefreshDatabase;

    public function test_checking_a_payment_does_not_block_paying_or_saving_a_set(): void
    {
        $user = User::factory()->create();

        for ($i = 0; $i < 25; $i++) {
            $this->asAppUser($user)->getJson('/api/v1/subscription/payments/latest')->assertNotFound();
        }

        $this->assertNotSame(429, $this->asAppUser($user)->postJson('/api/v1/subscription/subscribe', [])->status());
        $this->asAppUser($user)->postJson('/api/v1/study-sets', [])->assertUnprocessable();
    }

    public function test_each_limit_still_works(): void
    {
        $user = User::factory()->create();

        for ($i = 0; $i < 5; $i++) {
            $this->asAppUser($user)->postJson('/api/v1/subscription/subscribe', [])->assertOk();
        }
        $this->asAppUser($user)->postJson('/api/v1/subscription/subscribe', [])->assertStatus(429);
    }

    /** "throttle:5,1" without a name shares its counter with every other one. */
    public function test_every_limit_has_its_own_name(): void
    {
        $seen = [];
        foreach (Route::getRoutes() as $route) {
            if (! str_starts_with($route->getActionName(), 'App\\')) {
                continue;
            }
            foreach ($route->gatherMiddleware() as $middleware) {
                if (! is_string($middleware) || ! str_starts_with($middleware, 'throttle:')) {
                    continue;
                }
                $name = explode(',', $middleware)[2] ?? '';
                $this->assertNotSame('', $name, "{$route->uri()} has a limit without a name");
                $this->assertArrayNotHasKey($name, $seen, "{$route->uri()} shares the limit \"{$name}\" with " . ($seen[$name] ?? ''));
                $seen[$name] = $route->uri();
            }
        }
        $this->assertNotEmpty($seen);
    }
}
