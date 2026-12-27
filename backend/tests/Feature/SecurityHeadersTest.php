<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** Every web page and API answer carries the basic security headers. */
class SecurityHeadersTest extends TestCase
{
    use RefreshDatabase;

    public static function urls(): array
    {
        return [
            'landing page' => ['/'],
            'terms page'   => ['/terms'],
            'admin login'  => ['/admin/login'],
            'api'          => ['/api/v1/config'],
            'not found'    => ['/no-such-page'],
        ];
    }

    #[DataProvider('urls')]
    public function test_security_headers(string $url): void
    {
        $response = $this->get($url, ['X-API-KEY' => config('api.key')]);

        $response->assertHeader('X-Content-Type-Options', 'nosniff');
        $response->assertHeader('X-Frame-Options', 'SAMEORIGIN');
        $response->assertHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
        $response->assertHeader('Permissions-Policy');
    }

    public function test_hsts_only_over_https(): void
    {
        $this->get('https://localhost/')->assertHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
        $this->get('http://localhost/')->assertHeaderMissing('Strict-Transport-Security');
    }
}
