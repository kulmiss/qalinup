<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Artisan;
use Tests\TestCase;

/**
 * Every migration must run, roll back and run again, so a bad deploy
 * can be undone with `php artisan migrate:rollback`.
 * CI runs this on SQLite and on MySQL (like the live server).
 */
class MigrationsTest extends TestCase
{
    public function test_migrations_run_roll_back_and_run_again(): void
    {
        $this->assertSame(0, Artisan::call('migrate:fresh', ['--force' => true]), Artisan::output());
        $this->assertSame(0, Artisan::call('migrate:reset', ['--force' => true]), Artisan::output());
        $this->assertSame(0, Artisan::call('migrate', ['--force' => true]), Artisan::output());
    }
}
