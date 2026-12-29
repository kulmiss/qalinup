<?php

namespace Tests\Feature;

use Closure;
use Illuminate\Database\QueryException;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use PDOException;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** Every API request is counted in the cache: a deadlock there was a server error. */
class CacheDeadlockTest extends TestCase
{
    #[DataProvider('cacheWork')]
    public function test_a_deadlock_in_the_cache_is_tried_again(string $sql, Closure $work): void
    {
        // Its own database, so no test transaction is around it.
        config([
            'database.connections.side' => ['driver' => 'sqlite', 'database' => ':memory:', 'prefix' => ''],
            'cache.stores.database.connection' => 'side',
        ]);
        Schema::connection('side')->create('cache', function (Blueprint $table) {
            $table->string('key')->primary();
            $table->text('value');
            $table->integer('expiration');
        });

        $store = Cache::store('database');
        $store->put('n', 1, 60);

        // MySQL's answer when two requests block each other, one time.
        $hits = 0;
        DB::connection('side')->beforeExecuting(function (string $query, array $bindings) use (&$hits, $sql) {
            if (str_starts_with($query, $sql) && str_contains($query, '"cache"') && $hits++ === 0) {
                throw new QueryException('mysql', $query, $bindings, new PDOException(
                    'SQLSTATE[40001]: Serialization failure: 1213 Deadlock found when trying to get lock; try restarting transaction'
                ));
            }
        });

        $work($store);
        $this->assertGreaterThan(1, $hits);
    }

    public static function cacheWork(): array
    {
        return [
            'add'    => ['insert or ignore', fn ($c) => self::assertTrue($c->add('new', 5, 60))],
            'put'    => ['insert', fn ($c) => self::assertTrue($c->put('new', 5, 60))],
            'count'  => ['update', fn ($c) => self::assertSame(2, $c->increment('n'))],
            'forget' => ['delete', fn ($c) => self::assertTrue($c->forget('n'))],
        ];
    }
}
