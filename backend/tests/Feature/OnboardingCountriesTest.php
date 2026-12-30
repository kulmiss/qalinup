<?php

namespace Tests\Feature;

use App\Http\Controllers\Api\OnboardingController;
use App\Models\Config;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The "countries" row is typed by hand in Nova: a mistake must not stop new students. */
class OnboardingCountriesTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_wrong_row_is_left_out(): void
    {
        Config::updateOrCreate(['key' => 'countries'], ['value' => json_encode([
            ['code' => ['SO'], 'name' => 'Wrong'],
            ['code' => 'KE', 'name' => ['a' => 1]],
            ['code' => 'SO', 'name' => 'Somalia'],
        ])]);
        Config::flushMemo();

        $this->assertSame(['KE' => 'KE', 'SO' => 'Somalia'], OnboardingController::countries());

        $this->asAppUser(User::factory()->create())
            ->postJson('/api/v1/onboarding', ['level' => 'university', 'goal' => 'exam', 'country' => 'SO'])
            ->assertOk();
    }
}
