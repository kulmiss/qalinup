<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class AppVersionTest extends TestCase
{
    use RefreshDatabase;

    private function minimum(string $version): void
    {
        DB::table('configs')->updateOrInsert(
            ['key' => 'app_update'],
            ['value' => json_encode(['minimum_version' => $version]), 'created_at' => now(), 'updated_at' => now()],
        );
    }

    private function hit(string $build, ?string $name = null)
    {
        $headers = ['X-API-KEY' => config('api.key'), 'X-App-Version' => $build, 'Accept' => 'application/json'];
        if ($name !== null) {
            $headers['X-App-Version-Name'] = $name;
        }

        return $this->postJson('/api/v1/auth/login', [], $headers);
    }

    public function test_build_number_minimum(): void
    {
        $this->minimum('366');

        $this->hit('365')->assertStatus(426)->assertJsonPath('update_required', true);
        $this->hit('366')->assertOk();
        $this->hit('367', '3.67.0')->assertOk();
    }

    public function test_version_name_minimum(): void
    {
        $this->minimum('3.67.0');

        $this->hit('366', '3.66.0')->assertStatus(426);
        $this->hit('367', '3.67.0')->assertOk();
        // Too old to send its version name: must update.
        $this->hit('366')->assertStatus(426);
    }

    public function test_version_header_is_required(): void
    {
        $this->postJson('/api/v1/auth/login', [], ['X-API-KEY' => config('api.key')])->assertStatus(400);
    }
}
