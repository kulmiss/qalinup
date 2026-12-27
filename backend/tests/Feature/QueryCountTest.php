<?php

namespace Tests\Feature;

use App\Models\Config;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * Pages must not run one query per item (N+1). Uses the database cache
 * store, like the live server, so cache lookups count as queries too.
 */
class QueryCountTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        config(['cache.default' => 'database']);
        Artisan::call('db:seed', ['--class' => 'AchievementSeeder', '--force' => true]);
    }

    private function queriesFor(string $url, User $user): int
    {
        $count = 0;
        DB::listen(function () use (&$count) { $count++; });
        $this->asAppUser($user)->getJson($url)->assertOk();

        return $count;
    }

    public function test_achievements_page_has_no_n_plus_1(): void
    {
        $user = User::factory()->create();
        $this->queriesFor('/api/v1/achievements', $user); // first visit unlocks / warms caches

        $this->assertLessThan(60, $this->queriesFor('/api/v1/achievements', $user));
    }

    public function test_config_values_are_read_once_per_request_and_fresh_after_a_change(): void
    {
        Config::updateOrCreate(['key' => 'app_name'], ['value' => 'QalinUp']);

        $reads = 0;
        DB::listen(function ($q) use (&$reads) {
            if (str_contains($q->sql, 'from "cache"') || str_contains($q->sql, 'from `cache`')) {
                $reads++;
            }
        });
        for ($i = 0; $i < 50; $i++) {
            $this->assertSame('QalinUp', Config::appName());
        }
        $this->assertLessThanOrEqual(2, $reads, 'app_name read from the cache store on every call');

        // A change in Nova is seen right away.
        Config::where('key', 'app_name')->first()->update(['value' => 'Ilays']);
        $this->assertSame('Ilays', Config::appName());
    }
}
