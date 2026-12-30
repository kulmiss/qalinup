<?php

namespace Tests\Feature;

use App\Models\Payment;
use App\Models\Plan;
use App\Models\User;
use App\Services\EmailService;
use App\Services\PaymentService;
use App\Services\PushService;
use App\Services\WaafiService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class SubscriptionTest extends TestCase
{
    use RefreshDatabase;

    private Plan $plan;

    protected function setUp(): void
    {
        parent::setUp();
        // No real pushes, emails or Waafi calls in tests.
        $this->mock(PushService::class)->shouldIgnoreMissing();
        $this->mock(EmailService::class)->shouldIgnoreMissing();
        $this->mock(WaafiService::class, fn ($m) => $m->shouldReceive('pay')->andReturn([
            'success' => false, 'pending' => true, 'transaction_id' => null, 'message' => 'No answer', 'code' => null,
        ]));

        $this->plan = Plan::create(['name' => 'Monthly', 'price' => 2.00, 'days' => 30, 'is_active' => true]);
    }

    private function pendingPayment(User $user, string $phone): Payment
    {
        return Payment::create([
            'user_id' => $user->id, 'plan_id' => $this->plan->id, 'phone' => $phone,
            'amount' => 2.00, 'status' => 'pending', 'reference_id' => 'REF-' . uniqid(),
        ]);
    }

    public function test_starting_a_payment_does_not_lock_the_phone(): void
    {
        $user = User::factory()->create();

        $this->asAppUser($user)
            ->postJson('/api/v1/subscription/subscribe', ['plan_id' => $this->plan->id, 'phone' => '615000001', 'async' => true])
            ->assertOk()
            ->assertJsonPath('status', true);

        $this->assertNull($user->fresh()->phone);
        $this->assertDatabaseHas('payments', ['user_id' => $user->id, 'phone' => '615000001', 'status' => 'pending']);
    }

    public function test_one_number_gets_at_most_10_payment_requests_an_hour(): void
    {
        // Different accounts, same number. "61500000x" is somebody's phone.
        $ask = fn (string $phone, array $headers = []) => $this->asAppUser(User::factory()->create())
            ->postJson('/api/v1/subscription/subscribe', ['plan_id' => $this->plan->id, 'phone' => $phone, 'async' => true], $headers)
            ->assertOk();

        for ($i = 0; $i < 10; $i++) {
            $ask('615000009')->assertJsonPath('status', true);
        }
        $ask('615000009')->assertJsonPath('status', false)
            ->assertJsonPath('message', 'Too many payment requests for this number. Please try again in an hour.');
        $this->assertStringContainsString('saacad', $ask('615000009', ['X-App-Locale' => 'so'])->json('message'));
        $this->assertSame(10, Payment::where('phone', '615000009')->count());

        // Other numbers are fine, and this one is too after an hour.
        $ask('615000008')->assertJsonPath('status', true);
        $this->travel(61)->minutes();
        $ask('615000009')->assertJsonPath('status', true);
    }

    public function test_following_an_open_payment_does_not_count_as_a_request(): void
    {
        $user = User::factory()->create();
        $body = ['plan_id' => $this->plan->id, 'phone' => '615000007', 'async' => true];

        for ($i = 0; $i < 15; $i++) {
            $this->travel(13)->seconds(); // stays under 5 a minute
            $this->pendingPaymentIsFresh($user);
            $this->asAppUser($user)->postJson('/api/v1/subscription/subscribe', $body)->assertOk()->assertJsonPath('status', true);
        }
        $this->assertSame(1, Payment::where('user_id', $user->id)->count());
    }

    private function pendingPaymentIsFresh(User $user): void
    {
        Payment::where('user_id', $user->id)->update(['created_at' => now()]);
    }

    public function test_price_comes_from_the_server(): void
    {
        $user = User::factory()->create();

        $this->asAppUser($user)->postJson('/api/v1/subscription/subscribe', [
            'plan_id' => $this->plan->id, 'phone' => '615000002', 'async' => true, 'amount' => 0.01,
        ])->assertOk();

        $this->assertEquals(2.00, (float) Payment::first()->amount);
    }

    public function test_paid_payment_links_the_phone_and_gives_plus_once(): void
    {
        $user = User::factory()->create();
        $payment = $this->pendingPayment($user, '615000003');
        $service = app(PaymentService::class);

        $this->assertTrue($service->markPaid($payment, 'TX-1', 'test'));
        $this->assertFalse($service->markPaid($payment, 'TX-1', 'webhook again'));

        $user->refresh();
        $this->assertSame('615000003', $user->phone);
        $this->assertTrue($user->is_premium);
        $this->assertSame(1, $user->subscriptions()->count());
    }

    public function test_number_owned_by_another_account_is_not_linked_but_plus_is_given(): void
    {
        User::factory()->create()->forceFill(['phone' => '615000004'])->save();
        $user = User::factory()->create();

        app(PaymentService::class)->markPaid($this->pendingPayment($user, '615000004'), 'TX-2', 'test');

        $user->refresh();
        $this->assertNull($user->phone);
        $this->assertTrue($user->is_premium);
    }

    public function test_two_accounts_paying_from_one_number_at_the_same_moment_both_get_plus(): void
    {
        $first = User::factory()->create();
        $second = User::factory()->create();
        $payment = $this->pendingPayment($second, '611111111');

        // The other payment links the number just after this one checked it.
        User::updating(function (User $user) use ($first, $second) {
            if ($user->id === $second->id && $user->isDirty('phone')) {
                DB::table('users')->where('id', $first->id)->update(['phone' => '611111111']);
            }
        });

        $this->assertTrue(app(PaymentService::class)->markPaid($payment, 'TX-1', 'Approved'));

        $this->assertSame('paid', $payment->fresh()->status);
        $this->assertTrue($second->fresh()->is_premium);
        $this->assertNull($second->fresh()->phone);
    }

    public function test_payment_confirmed_while_the_account_is_deleted_is_no_error(): void
    {
        $user = User::factory()->create();
        $payment = $this->pendingPayment($user, '615000005');
        $user->delete();

        $this->assertFalse(app(PaymentService::class)->markPaid($payment, 'TX-1', 'Approved'));
    }

    public function test_failed_never_undoes_paid(): void
    {
        $payment = $this->pendingPayment(User::factory()->create(), '615000005');
        $service = app(PaymentService::class);
        $service->markPaid($payment, 'TX-3', 'test');

        $this->assertFalse($service->markFailed($payment, 'late decline'));
        $this->assertSame('paid', $payment->fresh()->status);
    }

    public function test_typing_a_phone_in_settings_no_longer_links_it(): void
    {
        $user = User::factory()->create();

        $this->asAppUser($user)->postJson('/api/v1/user/phone', ['phone' => '615000006'])
            ->assertJsonPath('status', false);

        $this->assertNull($user->fresh()->phone);
    }

    public function test_history_lists_payments_and_periods(): void
    {
        $user = User::factory()->create();
        app(PaymentService::class)->markPaid($this->pendingPayment($user, '615000007'), 'TX-4', 'test');
        $this->pendingPayment($user, '615000007')->update(['status' => 'failed', 'note' => 'Declined: cancelled']);

        $res = $this->asAppUser($user)->getJson('/api/v1/subscription/history')
            ->assertOk()
            ->assertJsonPath('status', true)
            ->assertJsonPath('data.subscription.is_premium', true)
            ->assertJsonPath('data.subscription.trial_available', false)
            ->assertJsonCount(2, 'data.payments')
            ->assertJsonCount(1, 'data.periods')
            ->assertJsonPath('data.periods.0.source', 'paid')
            ->assertJsonPath('data.periods.0.state', 'active');

        $states = collect($res->json('data.payments'))->pluck('state')->sort()->values()->all();
        $this->assertSame(['failed', 'paid'], $states);
        $this->assertGreaterThanOrEqual(29, $res->json('data.days_left'));
    }

    public function test_history_only_shows_your_own_payments(): void
    {
        $other = User::factory()->create();
        $this->pendingPayment($other, '615000008');

        $this->asAppUser(User::factory()->create())->getJson('/api/v1/subscription/history')
            ->assertJsonCount(0, 'data.payments');
    }

    public function test_there_is_no_free_trial(): void
    {
        $this->asAppUser(User::factory()->create())->getJson('/api/v1/subscription/plans')
            ->assertJsonPath('data.0.trial_days', 0);

        $this->postJson('/api/v1/subscription/trial', ['plan_id' => $this->plan->id])->assertNotFound();
    }
}
