<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Indexes for the queries the app and Nova run most:
 * feed / home (public + newest), cards per set, premium checks,
 * Nova cards (counts by date and status).
 */
return new class extends Migration
{
    private array $indexes = [
        'posts'         => [['visible_to', 'deleted_at', 'created_at']],
        'study_sets'    => [
            ['visible_to', 'deleted_at', 'created_at'],
            ['visible_to', 'deleted_at', 'updated_at'],
            ['user_id', 'created_at'],
        ],
        'flashcards'    => [['study_set_id', 'position'], ['created_at']],
        'users'         => [['is_admin'], ['premium_until'], ['created_at']],
        'payments'      => [['status', 'created_at']],
        'subscriptions' => [['user_id', 'ends_at'], ['ends_at']],
        'reports'       => [['status', 'created_at']],
    ];

    public function up(): void
    {
        foreach ($this->indexes as $table => $sets) {
            Schema::table($table, function (Blueprint $t) use ($table, $sets) {
                foreach ($sets as $columns) {
                    if (! Schema::hasIndex($table, $columns)) {
                        $t->index($columns);
                    }
                }
            });
        }
    }

    public function down(): void
    {
        foreach ($this->indexes as $table => $sets) {
            Schema::table($table, function (Blueprint $t) use ($table, $sets) {
                foreach ($sets as $columns) {
                    $name = $table . '_' . implode('_', $columns) . '_index';
                    if (! Schema::hasIndex($table, $name)) {
                        continue;
                    }

                    // MySQL quietly dropped its own foreign-key index on
                    // e.g. user_id when this (user_id, ...) index was added,
                    // and won't drop this one while the foreign key needs it.
                    // Give the foreign key its own index back first.
                    $lead = $columns[0];
                    if (count($columns) > 1 && str_ends_with($lead, '_id') && ! Schema::hasIndex($table, [$lead])) {
                        $t->index([$lead]);
                    }

                    $t->dropIndex($name);
                }
            });
        }
    }
};
