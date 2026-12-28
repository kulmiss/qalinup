<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\EmailService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Mockery;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->mock(EmailService::class)->shouldIgnoreMissing();
    }

    /** Firebase says the ID token belongs to these claims (or is invalid). */
    private function firebaseReturns(?array $claims): void
    {
        $auth = Mockery::mock();
        if ($claims === null) {
            $auth->shouldReceive('verifyIdToken')->andThrow(new \RuntimeException('bad token'));
        } else {
            $bag = new class($claims) {
                public function __construct(private array $c) {}
                public function get(string $k, mixed $default = null): mixed { return $this->c[$k] ?? $default; }
            };
            $token = Mockery::mock();
            $token->shouldReceive('claims')->andReturn($bag);
            $auth->shouldReceive('verifyIdToken')->andReturn($token);
        }
        Firebase::shouldReceive('auth')->andReturn($auth);
    }

    private function login(array $body)
    {
        return $this->withHeaders($this->appHeaders())->postJson('/api/v1/auth/login', $body);
    }

    public function test_api_key_is_required(): void
    {
        $this->postJson('/api/v1/auth/login', [], ['X-App-Version' => '99999'])
            ->assertStatus(401);
    }

    public function test_login_without_id_token_is_refused_even_with_email_and_uid(): void
    {
        $victim = User::factory()->create(['uid' => 'uid-123', 'email' => 'victim@example.com']);

        $this->login(['email' => $victim->email, 'uid' => 'uid-123'])
            ->assertOk()
            ->assertJsonPath('status', false)
            ->assertJsonMissingPath('token');
    }

    public function test_valid_id_token_creates_the_user_and_returns_a_token(): void
    {
        $this->firebaseReturns([
            'sub' => 'firebase-uid-1', 'email' => 'New@Example.com', 'email_verified' => true,
            'name' => 'Amina Ali', 'picture' => 'https://lh3.googleusercontent.com/a.png',
        ]);

        $this->login(['id_token' => 'good-token'])
            ->assertOk()
            ->assertJsonPath('status', true)
            ->assertJsonPath('is_new_user', true)
            ->assertJsonPath('user.email', 'new@example.com');

        $this->assertDatabaseHas('users', ['uid' => 'firebase-uid-1', 'email' => 'new@example.com']);
    }

    public function test_same_google_account_logs_into_the_same_user(): void
    {
        $user = User::factory()->create(['uid' => 'firebase-uid-2', 'email' => 'me@example.com']);
        $this->firebaseReturns(['sub' => 'firebase-uid-2', 'email' => 'me@example.com', 'email_verified' => true]);

        $this->login(['id_token' => 'good-token'])
            ->assertJsonPath('status', true)
            ->assertJsonPath('is_new_user', false);

        $this->assertSame(1, User::count());
        $this->assertSame(1, $user->tokens()->count());
    }

    public function test_unverified_email_is_refused(): void
    {
        $this->firebaseReturns(['sub' => 'x', 'email' => 'x@example.com', 'email_verified' => false]);

        $this->login(['id_token' => 'token'])->assertJsonPath('status', false);
        $this->assertSame(0, User::count());
    }

    public function test_an_email_google_says_nothing_about_is_refused(): void
    {
        $victim = User::factory()->create(['uid' => 'uid-1', 'email' => 'victim@example.com']);
        $this->firebaseReturns(['sub' => 'other', 'email' => 'victim@example.com']);

        $this->login(['id_token' => 'token'])->assertJsonPath('status', false)->assertJsonMissingPath('token');
        $this->assertSame(0, $victim->tokens()->count());
    }

    /** MySQL treats é and e as the same letter in an email; we must not. */
    public function test_a_look_alike_email_never_opens_someone_elses_account(): void
    {
        $victim = User::factory()->create(['uid' => 'uid-1', 'email' => 'jose@example.com']);
        $this->firebaseReturns(['sub' => 'other', 'email' => 'josé@example.com', 'email_verified' => true]);

        $this->login(['id_token' => 'token']);
        $this->assertSame(0, $victim->tokens()->count());
    }

    public function test_an_old_account_without_uid_is_still_found_by_email(): void
    {
        $old = User::factory()->create(['uid' => null, 'email' => 'old@example.com']);
        $this->firebaseReturns(['sub' => 'new-uid', 'email' => 'Old@example.com', 'email_verified' => true]);

        $this->login(['id_token' => 'token'])->assertJsonPath('is_new_user', false);
        $this->assertSame('new-uid', $old->fresh()->uid);
    }

    public function test_invalid_id_token_is_refused(): void
    {
        $this->firebaseReturns(null);

        $this->login(['id_token' => 'forged'])->assertJsonPath('status', false);
        $this->assertSame(0, User::count());
    }

    public function test_tokens_expire(): void
    {
        $this->assertGreaterThan(0, (int) config('sanctum.expiration'));
    }
}
