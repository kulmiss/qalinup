<?php

namespace Tests\Feature;

use App\Models\GameRun;
use App\Models\StudySet;
use App\Models\User;
use App\Services\LeaderboardNotifier;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * The app re-sends a score when the answer is slow. If the second request
 * arrives while the first is still running, the run must count once:
 * one play, one "you were passed" push, never a 500 from the unique index.
 */
class GameRunRaceTest extends TestCase
{
    use RefreshDatabase;

    private User $player;
    private StudySet $set;

    protected function setUp(): void
    {
        parent::setUp();
        $this->player = User::factory()->create();
        $this->set = StudySet::create(['user_id' => User::factory()->create()->id, 'title' => 'Biology', 'visible_to' => 'everyone']);
    }

    private function startRun(string $mode, int $secondsAgo, ?int $seconds = null): string
    {
        $run = GameRun::start($this->player->id, $this->set->id, $mode, $seconds);
        $run->update(['started_ms' => (int) round(microtime(true) * 1000) - $secondsAgo * 1000]);

        return $run->token;
    }

    /** While this request reads the run, the other copy of it finishes first. */
    private function otherCopyWinsTheRace(): void
    {
        $done = false;
        GameRun::retrieved(function (GameRun $run) use (&$done) {
            if (! $done) {
                $done = true;
                GameRun::whereKey($run->id)->update(['used_at' => now()]);
            }
        });
    }

    public function test_a_match_score_sent_twice_at_once_counts_once(): void
    {
        $this->mock(LeaderboardNotifier::class)->shouldNotReceive('match');
        $token = $this->startRun('match', 20);
        $this->otherCopyWinsTheRace();

        $this->asAppUser($this->player)
            ->postJson("/api/v1/study-sets/{$this->set->id}/match-scores", ['time_ms' => 19500, 'run' => $token])
            ->assertOk();

        $this->assertDatabaseCount('match_scores', 0); // the other copy saves it
    }

    public function test_a_speed_score_sent_twice_at_once_counts_once(): void
    {
        $this->mock(LeaderboardNotifier::class)->shouldNotReceive('speedRound');
        $token = $this->startRun('speed', 31, 30);
        $this->otherCopyWinsTheRace();

        $this->asAppUser($this->player)
            ->postJson("/api/v1/study-sets/{$this->set->id}/speed-round-scores", [
                'seconds' => 30, 'score' => 50, 'correct' => 5, 'wrong' => 0, 'best_streak' => 5, 'run' => $token,
            ])
            ->assertOk();

        $this->assertDatabaseCount('speed_round_scores', 0);
    }
}
