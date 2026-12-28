<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\AdminSeeder;
use Illuminate\Auth\Notifications\ResetPassword;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

/** The admin panel's login (Nova). */
class AdminLoginTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->admin = User::factory()->create(['email' => 'boss@example.com', 'password' => Hash::make('right-password')]);
        $this->admin->forceFill(['is_admin' => true])->save();
    }

    private function login(string $password = 'right-password')
    {
        return $this->postJson('/admin/login', ['email' => 'boss@example.com', 'password' => $password]);
    }

    public function test_wrong_passwords_are_limited(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->login('wrong')->assertUnprocessable();
        }
        $this->login('wrong')->assertStatus(429);
    }

    public function test_wrong_two_factor_codes_are_limited(): void
    {
        $this->admin->forceFill([
            'two_factor_secret'         => encrypt('JBSWY3DPEHPK3PXP'),
            'two_factor_recovery_codes' => encrypt(json_encode(['good-recovery-code'])),
            'two_factor_confirmed_at'   => now(),
        ])->save();
        $this->login()->assertOk()->assertJsonPath('two_factor', true);

        $url = '/admin/user-security/two-factor-challenge';
        for ($i = 0; $i < 5; $i++) {
            $this->postJson($url, ['code' => '000000'])->assertUnprocessable();
        }
        $this->postJson($url, ['code' => '000000'])->assertStatus(429);

        // A new address doesn't give new tries.
        $this->withServerVariables(['REMOTE_ADDR' => '10.9.8.7'])->postJson($url, ['code' => '000000'])->assertStatus(429);

        // The right code works again after a minute.
        $this->travel(61)->seconds();
        $this->postJson($url, ['recovery_code' => 'good-recovery-code'])->assertSuccessful();
        $this->assertAuthenticatedAs($this->admin, 'web');
    }

    public function test_password_reset_answers_the_same_for_every_email(): void
    {
        Notification::fake();
        $appUser = User::factory()->create(['email' => 'student@example.com']);

        $answers = collect(['boss@example.com', 'student@example.com', 'nobody@example.com'])
            ->map(fn ($email) => $this->postJson('/admin/password/email', ['email' => $email]))
            ->map(fn ($r) => [$r->status(), $r->getContent()]);

        $this->assertSame(200, $answers[0][0]);
        $this->assertCount(1, $answers->unique());

        // Only the admin gets the email.
        Notification::assertSentTo($this->admin, ResetPassword::class);
        Notification::assertNotSentTo($appUser, ResetPassword::class);
    }

    public function test_password_reset_emails_are_limited(): void
    {
        Notification::fake();
        for ($i = 0; $i < 10; $i++) {
            $this->postJson('/admin/password/email', ['email' => "x{$i}@example.com"]);
        }
        $this->postJson('/admin/password/email', ['email' => 'x@example.com'])->assertStatus(429);
    }

    public function test_an_admin_can_still_reset_the_password(): void
    {
        Notification::fake();
        $this->postJson('/admin/password/email', ['email' => 'boss@example.com'])->assertOk();

        $token = null;
        Notification::assertSentTo($this->admin, ResetPassword::class, function ($mail) use (&$token) {
            $token = $mail->token;

            return true;
        });
        $this->postJson('/admin/password/reset', [
            'token' => $token, 'email' => 'boss@example.com',
            'password' => 'a-new-password-1', 'password_confirmation' => 'a-new-password-1',
        ])->assertOk();

        $this->assertTrue(Hash::check('a-new-password-1', $this->admin->fresh()->password));
    }

    public function test_a_new_password_signs_out_other_browsers(): void
    {
        $this->login()->assertOk();
        $this->getJson('/nova-api/users')->assertOk();

        // Changed somewhere else (another browser, or the reset email).
        User::find($this->admin->id)->update(['password' => 'a-new-password-1']);
        $this->app['auth']->forgetGuards();

        $this->getJson('/nova-api/users')->assertUnauthorized();
    }

    public function test_changing_your_own_password_keeps_you_signed_in(): void
    {
        $this->login()->assertOk();
        $this->getJson('/nova-api/users')->assertOk();

        $this->putJson('/admin/user-security/password', [
            'current_password' => 'right-password',
            'password' => 'a-new-password-1', 'password_confirmation' => 'a-new-password-1',
        ])->assertSuccessful();
        $this->app['auth']->forgetGuards();

        $this->assertTrue(Hash::check('a-new-password-1', $this->admin->fresh()->password));
        $this->getJson('/nova-api/users')->assertOk();
    }

    public function test_a_server_never_gets_the_easy_default_password(): void
    {
        User::query()->delete();
        $this->app['env'] = 'production';
        (new AdminSeeder)->run();
        $this->app['env'] = 'testing';

        $admin = User::where('is_admin', true)->sole();
        $this->assertFalse(Hash::check('admin', $admin->password));
    }
}
