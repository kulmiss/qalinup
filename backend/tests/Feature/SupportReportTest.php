<?php

namespace Tests\Feature;

use App\Models\SupportReport;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SupportReportTest extends TestCase
{
    use RefreshDatabase;

    /** Everything the app sends must be saved, not only the fields with a rule. */
    public function test_the_whole_report_is_saved(): void
    {
        $user = User::factory()->create();

        $report = [
            'device' => ['app_version' => '3.66.0', 'platform' => 'android', 'model' => 'Pixel 8', 'os_version' => '15'],
            'state'  => ['connectivity' => 'wifi', 'battery' => ['level' => 80]],
            'logs'   => 'line 1',
        ];

        $this->asAppUser($user)
            ->postJson('/api/v1/support/report', ['note' => 'The app is slow', 'report' => $report])
            ->assertOk();

        $this->assertEquals($report, SupportReport::sole()->report);
    }
}
