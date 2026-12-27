<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ExampleTest extends TestCase
{
    use RefreshDatabase;

    public function test_landing_page_loads(): void
    {
        $this->get('/')->assertOk();
    }

    public function test_removed_test_endpoints_are_gone(): void
    {
        $this->get('/api/hello')->assertNotFound();
        $this->get('/api/test5')->assertNotFound();
    }
}
