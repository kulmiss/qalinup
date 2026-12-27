<?php

namespace Tests\Feature;

use App\Models\Flashcard;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

/** Progress saved before smart review existed gets a review date. */
class ReviewMigrationTest extends TestCase
{
    private const FILE = 'database/migrations/2026_12_27_100000_add_review_schedule_to_flashcard_progress.php';

    public function test_existing_progress_gets_a_schedule_and_rollback_keeps_it(): void
    {
        Artisan::call('migrate:fresh', ['--force' => true]);
        $migration = require base_path(self::FILE);
        $migration->down();
        $this->assertFalse(Schema::hasColumn('flashcard_progress', 'due_at'));

        $user = User::factory()->create();
        $set  = StudySet::create(['user_id' => $user->id, 'title' => 'Old', 'visible_to' => 'everyone']);
        foreach (['learning', 'mastered'] as $status) {
            $card = Flashcard::create(['study_set_id' => $set->id, 'term' => $status, 'definition' => 'd']);
            DB::table('flashcard_progress')->insert([
                'user_id' => $user->id, 'flashcard_id' => $card->id, 'status' => $status,
                'times_known' => 4, 'created_at' => '2026-11-30 08:00:00', 'updated_at' => '2026-11-30 08:00:00',
            ]);
        }

        $migration->up();

        $rows = DB::table('flashcard_progress')->get()->keyBy('status');
        $this->assertSame('2026-11-30 08:00:00', $rows['learning']->due_at);
        $this->assertSame([0, 0], [(int) $rows['learning']->reps, (int) $rows['learning']->interval_days]);
        $this->assertSame('2026-12-01 08:00:00', $rows['mastered']->due_at);
        $this->assertSame([1, 1], [(int) $rows['mastered']->reps, (int) $rows['mastered']->interval_days]);
        $this->assertSame(2.5, (float) $rows['mastered']->ease);
        $this->assertSame('2026-11-30 08:00:00', $rows['mastered']->updated_at, 'last studied is unchanged');

        $migration->down();
        $this->assertSame(2, DB::table('flashcard_progress')->where('times_known', 4)->count());

        Artisan::call('migrate:fresh', ['--force' => true]);
    }
}
