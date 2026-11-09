<?php

namespace Tests\Unit;

use App\Models\GameRun;
use Tests\TestCase;

class GameRunRulesTest extends TestCase
{
    private function startedAgo(int $ms): GameRun
    {
        return new GameRun(['started_ms' => (int) round(microtime(true) * 1000) - $ms]);
    }

    public function test_speed_points_match_the_app_scoring(): void
    {
        // Streak multiplier: 1,1,2,2,2,3,3,3,4,4... (x10 points)
        $this->assertSame(0, GameRun::maxSpeedPoints(0, 0));
        $this->assertSame(10, GameRun::maxSpeedPoints(1, 1));
        $this->assertSame(20, GameRun::maxSpeedPoints(2, 1));
        $this->assertSame(40, GameRun::maxSpeedPoints(3, 3));
        $this->assertSame(250, GameRun::maxSpeedPoints(10, 10));
        $this->assertSame(80, GameRun::maxSpeedPoints(6, 3)); // two streaks of 3
    }

    public function test_match_time_must_match_the_server_clock(): void
    {
        $run = $this->startedAgo(20_000);

        $this->assertTrue($run->matchTimeIsReal(19_000));
        $this->assertTrue($run->matchTimeIsReal(22_000)); // slow "start" request
        $this->assertFalse($run->matchTimeIsReal(5_000));
    }

    public function test_speed_round_checks(): void
    {
        $run = $this->startedAgo(30_500);

        $this->assertTrue($run->speedScoreIsReal(30, 250, 10, 0, 10));
        $this->assertFalse($run->speedScoreIsReal(30, 260, 10, 0, 10), 'more than possible');
        $this->assertFalse($run->speedScoreIsReal(30, 50, 10, 0, 10), 'less than 10 per answer');
        $this->assertFalse($run->speedScoreIsReal(30, 250, 10, 0, 11), 'streak longer than answers');
        $this->assertFalse($this->startedAgo(2_000)->speedScoreIsReal(60, 100, 10, 0, 10), 'round never ran');
    }
}
