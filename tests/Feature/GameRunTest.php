<?php

namespace Tests\Feature;

use App\Models\GameRun;
use App\Models\StudySet;
use App\Models\User;
use App\Services\LeaderboardNotifier;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class GameRunTest extends TestCase
{
    use RefreshDatabase;

    private User $player;
    private StudySet $set;

    protected function setUp(): void
    {
        parent::setUp();
        $this->mock(LeaderboardNotifier::class)->shouldIgnoreMissing();
        $this->player = User::factory()->create();
        $this->set = StudySet::create(['user_id' => User::factory()->create()->id, 'title' => 'Biology', 'visible_to' => 'everyone']);
    }

    /** Starts a run like the app does, as if it began $secondsAgo seconds ago. */
    private function startRun(string $mode, int $secondsAgo, ?int $seconds = null): string
    {
        $token = $this->asAppUser($this->player)
            ->postJson("/api/v1/study-sets/{$this->set->id}/game-runs", array_filter(['mode' => $mode, 'seconds' => $seconds]))
            ->assertCreated()
            ->json('data.run');

        GameRun::where('token', $token)->update(['started_ms' => (int) round(microtime(true) * 1000) - $secondsAgo * 1000]);

        return $token;
    }

    private function match(array $body)
    {
        return $this->asAppUser($this->player)->postJson("/api/v1/study-sets/{$this->set->id}/match-scores", $body);
    }

    public function test_match_score_without_a_run_is_refused(): void
    {
        $this->match(['time_ms' => 20000])->assertStatus(422);
        $this->assertDatabaseCount('match_scores', 0);
    }

    public function test_real_match_time_is_saved(): void
    {
        $run = $this->startRun('match', 20);

        $this->match(['time_ms' => 19500, 'run' => $run])->assertOk()->assertJsonPath('my_best_ms', 19500);
    }

    public function test_faked_match_time_is_refused(): void
    {
        $run = $this->startRun('match', 60);

        $this->match(['time_ms' => 3000, 'run' => $run])->assertStatus(422);
        $this->assertDatabaseCount('match_scores', 0);
    }

    public function test_a_run_counts_once(): void
    {
        $run = $this->startRun('match', 20);
        $this->match(['time_ms' => 19500, 'run' => $run])->assertOk();

        // Sent again (lost answer): the board comes back, nothing changes.
        $this->match(['time_ms' => 19500, 'run' => $run])->assertOk();
        $this->assertSame(1, (int) \DB::table('match_scores')->value('plays'));
    }

    public function test_someone_elses_run_does_not_work(): void
    {
        $run = $this->startRun('match', 20);

        $this->asAppUser(User::factory()->create())
            ->postJson("/api/v1/study-sets/{$this->set->id}/match-scores", ['time_ms' => 19500, 'run' => $run])
            ->assertStatus(422);
    }

    public function test_real_speed_round_is_saved_and_inflated_points_are_refused(): void
    {
        // 10 right answers in one streak = 250 points at most.
        $this->assertSame(250, GameRun::maxSpeedPoints(10, 10));

        $speed = fn (array $b) => $this->asAppUser($this->player)
            ->postJson("/api/v1/study-sets/{$this->set->id}/speed-round-scores", $b);
        $base = ['seconds' => 30, 'correct' => 10, 'wrong' => 0, 'best_streak' => 10];

        $speed($base + ['score' => 250, 'run' => $this->startRun('speed', 31, 30)])->assertOk();
        $speed($base + ['score' => 900, 'run' => $this->startRun('speed', 31, 30)])->assertStatus(422);
        // A 30s round "finished" after 2 seconds.
        $speed($base + ['score' => 200, 'run' => $this->startRun('speed', 2, 30)])->assertStatus(422);
    }

    public function test_private_set_cannot_start_a_run(): void
    {
        $private = StudySet::create(['user_id' => User::factory()->create()->id, 'title' => 'Mine', 'visible_to' => 'just_me']);

        $this->asAppUser($this->player)
            ->postJson("/api/v1/study-sets/{$private->id}/game-runs", ['mode' => 'match'])
            ->assertNotFound();
    }
}
