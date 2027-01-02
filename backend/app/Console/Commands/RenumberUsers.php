<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * One-time tidy-up before launch: renumber the ids of EVERY table to
 * 1, 2, 3… with no gaps, and update every column that points at them.
 *
 *   php artisan ids:renumber --dry-run   (show the plan, change nothing)
 *   php artisan ids:renumber             (do it)
 *
 * Links are found three ways:
 *   - real foreign keys (from the database itself)
 *   - columns named like a table: study_set_id -> study_sets, user_id -> users
 *   - known user columns without that name (actor_id, created_by, …)
 *   - polymorphic pairs (tokenable_id + tokenable_type, reportable_*)
 *
 * Back up first. Meant for a small database before launch, not later.
 */
class RenumberUsers extends Command
{
    protected $signature = 'ids:renumber {--dry-run : Show what would change}';

    protected $description = 'Renumber every table from id 1 and update all references (one-time, before launch)';

    /** Framework tables: their own ids are left alone. */
    private const SKIP = [
        'migrations', 'cache', 'cache_locks', 'jobs', 'job_batches', 'failed_jobs',
        'sessions', 'password_reset_tokens', 'action_events', 'nova_notifications',
        'nova_field_attachments', 'nova_pending_field_attachments', 'notifications',
    ];

    /** Columns that point at users but aren't named user_id. */
    private const USER_COLUMNS = ['set_owner_id', 'actor_id', 'reporter_id', 'reviewed_by', 'created_by', 'owner_id', 'blocker_id', 'blocked_id'];

    /** Too much data for this to be a good idea. */
    private const MAX_ROWS = 200000;

    private const OFFSET = 1000000000;

    public function handle(): int
    {
        if (DB::getDriverName() !== 'mysql') {
            $this->error('MySQL only.');

            return self::FAILURE;
        }

        $columns = $this->columns();           // table => [column => type]
        $tables  = $this->idTables($columns);  // tables with an auto-increment id
        $links   = $this->links($columns, $tables);

        // Plan: per table, old id => new id (only ids that change).
        $plan = [];
        $rows = 0;
        foreach ($tables as $table) {
            $ids = DB::table($table)->orderBy('id')->pluck('id')->all();
            $rows += count($ids);
            $map = [];
            foreach ($ids as $i => $id) {
                if ((int) $id !== $i + 1) {
                    $map[(int) $id] = $i + 1;
                }
            }
            if ($map) {
                $plan[$table] = $map;
            }
        }

        if ($rows > self::MAX_ROWS) {
            $this->error("{$rows} rows: too big to renumber safely. Stopped.");

            return self::FAILURE;
        }

        if (!$plan) {
            $this->info('Every table already starts at 1 with no gaps. Nothing to do.');

            return self::SUCCESS;
        }

        $this->table(['Table', 'Ids that change', 'Updated in'], collect($plan)->map(fn ($map, $table) => [
            $table,
            count($map),
            collect($links[$table] ?? [])->map(fn ($l) => $l[0] . '.' . $l[1])->implode(', ') ?: '—',
        ])->values()->all());

        if ($this->option('dry-run')) {
            $this->info('Dry run: nothing changed.');

            return self::SUCCESS;
        }

        if (!$this->confirm('Back up first! Renumber every table now?', false)) {
            $this->info('Nothing changed.');

            return self::SUCCESS;
        }

        DB::statement('SET FOREIGN_KEY_CHECKS=0');
        try {
            DB::transaction(function () use ($plan, $links) {
                foreach ($plan as $table => $map) {
                    $this->renumber($table, $map, $links[$table] ?? []);
                    $this->line("  {$table}: " . count($map) . ' ids renumbered');
                }
            });
        } finally {
            DB::statement('SET FOREIGN_KEY_CHECKS=1');
        }

        foreach ($tables as $table) {
            DB::statement("ALTER TABLE `{$table}` AUTO_INCREMENT = 1");
        }
        Cache::flush();

        $this->info('Done. Every table now starts at 1.');

        return self::SUCCESS;
    }

    /**
     * Two passes (old -> old+OFFSET -> new) so an id never collides with
     * another row's id or with a unique index on the way.
     *
     * @param array<int,int> $map
     * @param array<int,array{0:string,1:string,2:?string,3:?string}> $refs
     */
    private function renumber(string $table, array $map, array $refs): void
    {
        foreach ([true, false] as $first) {
            foreach ($map as $old => $new) {
                $from = $first ? $old : $old + self::OFFSET;
                $to   = $first ? $old + self::OFFSET : $new;

                DB::table($table)->where('id', $from)->update(['id' => $to]);

                foreach ($refs as [$refTable, $refColumn, $typeColumn, $typeValue]) {
                    $q = DB::table($refTable)->where($refColumn, $from);
                    if ($typeColumn) {
                        $q->where($typeColumn, $typeValue);
                    }
                    $q->update([$refColumn => $to]);
                }
            }
        }
    }

    /** table => [column => data type], for this database. */
    private function columns(): array
    {
        $out = [];
        foreach (DB::select(
            'SELECT c.TABLE_NAME AS t, c.COLUMN_NAME AS c, c.DATA_TYPE AS d, c.EXTRA AS e
             FROM information_schema.COLUMNS c
             JOIN information_schema.TABLES tb ON tb.TABLE_SCHEMA = c.TABLE_SCHEMA AND tb.TABLE_NAME = c.TABLE_NAME
             WHERE c.TABLE_SCHEMA = DATABASE() AND tb.TABLE_TYPE = ?',
            ['BASE TABLE'],
        ) as $row) {
            $out[$row->t][$row->c] = ['type' => strtolower($row->d), 'extra' => strtolower((string) $row->e)];
        }

        return $out;
    }

    /** Tables with an auto-increment integer id that should be renumbered. */
    private function idTables(array $columns): array
    {
        $tables = [];
        foreach ($columns as $table => $cols) {
            if (in_array($table, self::SKIP, true)) {
                continue;
            }
            $id = $cols['id'] ?? null;
            if ($id && str_contains($id['extra'], 'auto_increment') && str_contains($id['type'], 'int')) {
                $tables[] = $table;
            }
        }
        sort($tables);

        return $tables;
    }

    /**
     * For each table: the columns elsewhere that hold its ids.
     * [refTable, refColumn, typeColumn|null, typeValue|null]
     */
    private function links(array $columns, array $tables): array
    {
        $links = [];
        $add = function (string $target, string $refTable, string $refColumn, ?string $typeCol = null, ?string $typeVal = null) use (&$links) {
            if ($refTable === $target && $refColumn === 'id') {
                return;
            }
            $links[$target]["{$refTable}.{$refColumn}.{$typeVal}"] = [$refTable, $refColumn, $typeCol, $typeVal];
        };

        // 1. Real foreign keys.
        foreach (DB::select(
            'SELECT TABLE_NAME AS t, COLUMN_NAME AS c, REFERENCED_TABLE_NAME AS rt FROM information_schema.KEY_COLUMN_USAGE
             WHERE TABLE_SCHEMA = DATABASE() AND REFERENCED_TABLE_NAME IS NOT NULL AND REFERENCED_COLUMN_NAME = ?',
            ['id'],
        ) as $fk) {
            if (in_array($fk->rt, $tables, true)) {
                $add($fk->rt, $fk->t, $fk->c);
            }
        }

        foreach ($columns as $refTable => $cols) {
            foreach ($cols as $col => $info) {
                if (!str_contains($info['type'], 'int')) {
                    continue; // string columns (transaction_id, …) are never row ids
                }

                // 2. Polymorphic: xxx_id + xxx_type.
                if (str_ends_with($col, '_id') && isset($cols[substr($col, 0, -3) . '_type'])) {
                    $typeCol = substr($col, 0, -3) . '_type';
                    foreach ($tables as $target) {
                        $model = 'App\\Models\\' . Str::studly(Str::singular($target));
                        if (class_exists($model)) {
                            $add($target, $refTable, $col, $typeCol, (new $model)->getMorphClass());
                        }
                    }
                    continue;
                }

                // 3. Named like a table: study_set_id -> study_sets.
                if (str_ends_with($col, '_id')) {
                    $target = Str::plural(substr($col, 0, -3));
                    if (in_array($target, $tables, true)) {
                        $add($target, $refTable, $col);
                    }
                }

                // 4. Other user columns.
                if (in_array($col, self::USER_COLUMNS, true) && in_array('users', $tables, true)) {
                    $add('users', $refTable, $col);
                }
            }
        }

        return array_map('array_values', $links);
    }
}
