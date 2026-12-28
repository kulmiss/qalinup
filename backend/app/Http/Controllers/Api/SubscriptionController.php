<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\Payment;
use App\Models\Plan;
use App\Models\Subscription;
use App\Services\PaymentService;
use App\Services\SubscriptionService;
use App\Services\WaafiService;
use Illuminate\Contracts\Cache\LockTimeoutException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Throwable;

class SubscriptionController extends Controller
{
    /** A pending payment younger than this blocks a new charge (no double pay). */
    private const PENDING_WINDOW_MINUTES = 3;

    /** Most payment requests one phone number can get in an hour. */
    private const REQUESTS_PER_HOUR = 10;

    /** GET /subscription/payments/latest looks this far back. */
    private const LATEST_WINDOW_MINUTES = 5;

    public function __construct(
        private SubscriptionService $subscriptions,
        private WaafiService $waafi,
        private PaymentService $payments,
    ) {}

    // GET /subscription
    public function status(Request $request)
    {
        return response()->json([
            'status' => true,
            'message' => 'Subscription fetched successfully',
            'data' => $this->subscriptions->status($request->user()),
        ]);
    }

    // GET /subscription/plans
    public function plans(Request $request)
    {
        $plans = Plan::where('is_active', true)->orderBy('price')->get()
            ->map(fn(Plan $plan) => [
                'id' => $plan->id,
                'name' => $plan->name,
                'price' => $plan->price,
                'days' => $plan->days,
                'trial_days' => 0, // no free trial (field kept for older app versions)
            ]);

        return response()->json([
            'status' => true,
            'message' => 'Plans fetched successfully',
            'data' => $plans,
        ]);
    }

    // GET /subscription/history
    //
    // The "My subscription" page: current status, every Plus period
    // (paid or given by the team) and every payment with its state and
    // receipt details. Newest first, last 100 of each.
    public function history(Request $request)
    {
        $user = $request->user();
        $now  = now();

        $periods = Subscription::with('plan:id,name')
            ->where('user_id', $user->id)
            ->orderByDesc('ends_at')
            ->limit(100)
            ->get()
            ->map(fn (Subscription $s) => [
                'id'        => $s->id,
                'plan'      => $s->plan?->name,
                'starts_at' => $s->starts_at?->toIso8601String(),
                'ends_at'   => $s->ends_at?->toIso8601String(),
                // paid = bought in the app, gift = added by the team (Nova)
                'source'    => $s->payment_id ? 'paid' : ($s->is_trial ? 'trial' : 'gift'),
                'state'     => match (true) {
                    $s->ends_at && $s->ends_at->lte($now)       => 'ended',
                    $s->starts_at && $s->starts_at->gt($now)    => 'upcoming',
                    default                                     => 'active',
                },
            ]);

        $payments = Payment::with('plan:id,name,days')
            ->where('user_id', $user->id)
            ->latest('id')
            ->limit(100)
            ->get()
            ->map(fn (Payment $p) => [
                'reference'      => $p->reference_id,
                'plan'           => $p->plan?->name,
                'days'           => $p->plan?->days,
                'amount'         => number_format((float) $p->amount, 2, '.', ''),
                'currency'       => 'USD',
                'phone'          => $p->phone,
                'state'          => $p->status, // paid | failed | pending
                'message'        => $this->failMessage($p),
                'transaction_id' => $p->status === 'paid' ? $p->transaction_id : null,
                'created_at'     => $p->created_at?->toIso8601String(),
                'updated_at'     => $p->updated_at?->toIso8601String(),
            ]);

        $status = $this->subscriptions->status($user);
        $until  = $user->premium_until;

        return response()->json([
            'status'  => true,
            'message' => 'Subscription history fetched successfully',
            'data'    => [
                'subscription' => $status,
                'days_left'    => $until && $until->gt($now)
                    ? (int) ceil($now->diffInHours($until) / 24)
                    : 0,
                'periods'      => $periods,
                'payments'     => $payments,
            ],
        ]);
    }

    // POST /subscription/subscribe  { plan_id, phone?, platform?, app_version?, async? }
    //
    // async=1 (current app): answers at once with a reference and charges
    // after the response is sent. The app polls GET /subscription/payments/{reference}.
    // Without async (old apps): waits for the result.
    public function subscribe(Request $request)
    {
        $user = $request->user();

        // Locked phone: a different number is never accepted.
        if ($user->phone && $request->filled('phone') && $request->phone !== $user->phone) {
            return response()->json([
                'status' => false,
                'message' => "Your account is linked to another phone number. It can't be changed.",
            ]);
        }

        $validator = validator($request->all(), [
            // Type first (bail): a list here must never reach the database check.
            'plan_id' => 'bail|required|integer|exists:plans,id',
            'phone' => [
                'bail',
                Rule::requiredIf(! $user->phone),
                'nullable',
                'string',
                'regex:/^[679]\d{8}$/',
                Rule::unique('users', 'phone')->ignore($user->id),
            ],
        ], [
            'phone.required' => 'Enter your phone number.',
            'phone.regex' => 'Enter a valid number, e.g. 61xxxxxxx.',
            'phone.string' => 'Enter a valid number, e.g. 61xxxxxxx.',
            'phone.unique' => 'This phone number is already used by another account.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
            ]);
        }

        $phone = $user->phone ?? $request->phone;
        $plan = Plan::where('is_active', true)->findOrFail($request->plan_id);

        // One subscribe at a time per user (double taps, retries after a timeout).
        $lock = Cache::lock("subscribe:{$user->id}", 15);
        try {
            $lock->block(5);
        } catch (LockTimeoutException) {
            return response()->json([
                'status' => false,
                'message' => 'A payment is already being started. Please wait a moment.',
            ]);
        }

        try {
            // A payment still waiting for the PIN: follow it instead of charging again.
            $open = $this->openPayment($user->id);
            if ($open) {
                return response()->json([
                    'status' => true,
                    'message' => 'Confirm the payment on your phone.',
                    'data' => ['reference' => $open->reference_id, 'pending' => true, 'resumed' => true],
                ]);
            }

            // Each request makes that phone ask for a PIN, and the number can
            // be anybody's: counted per number, whichever account sends it.
            $limit = "payment-requests:{$phone}";
            if (RateLimiter::tooManyAttempts($limit, self::REQUESTS_PER_HOUR)) {
                Log::warning('[SUBSCRIPTION] Too many requests for one number', ['user_id' => $user->id, 'phone' => '***' . substr($phone, -3)]);

                return response()->json([
                    'status' => false,
                    'message' => 'Too many payment requests for this number. Please try again in an hour.',
                ]);
            }
            RateLimiter::hit($limit, 3600);

            // The number is NOT linked to the account here. It is linked
            // only when a payment from it succeeds (PaymentService::markPaid),
            // so a typo or someone else's number never gets locked in.

            // Saved as pending first. The webhook finds it by reference_id.
            $payment = Payment::create([
                'user_id' => $user->id,
                'plan_id' => $plan->id,
                'phone' => $phone,
                'amount' => $plan->price, // price from the server, never the app
                'status' => 'pending',
                'reference_id' => 'REF-' . Str::upper(Str::random(16)),
            ]);
        } finally {
            $lock->release();
        }

        // The charge waits for the user's PIN. Keep running past the host's
        // 30s limit, and even if the app disconnects, so the result is saved.
        if (function_exists('set_time_limit')) {
            @set_time_limit(150);
        }
        ignore_user_abort(true);

        // Current app: answer now, charge after the response is sent.
        if ($request->boolean('async')) {
            app()->terminating(fn() => $this->charge($request, $payment, $phone, $plan));

            return response()->json([
                'status' => true,
                'message' => 'Confirm the payment on your phone.',
                'data' => ['reference' => $payment->reference_id, 'pending' => true],
            ]);
        }

        // Old apps: wait for the result.
        $outcome = $this->charge($request, $payment, $phone, $plan);

        return match ($outcome['state']) {
            'paid' => response()->json([
                'status' => true,
                'message' => __('Welcome to :app Plus!', ['app' => Config::appName()]),
                'data' => $this->subscriptions->status($user),
            ]),
            'pending' => response()->json([
                'status' => false,
                'pending' => true,
                'message' => "We couldn't confirm your payment yet. If money was taken, contact support. Don't pay again.",
            ]),
            default => response()->json([
                'status' => false,
                'message' => $outcome['message'],
            ]),
        };
    }

    // GET /subscription/payments/{reference}
    // {reference} can be "latest": the user's newest payment from the last
    // few minutes (used when the subscribe request timed out on the app).
    // state: pending | paid | failed
    public function paymentStatus(Request $request, string $reference)
    {
        $user = $request->user();

        $payment = $reference === 'latest'
            ? Payment::where('user_id', $user->id)
                ->where('created_at', '>=', now()->subMinutes(self::LATEST_WINDOW_MINUTES))
                ->latest('id')
                ->first()
            : Payment::where('user_id', $user->id)
                ->where('reference_id', $reference)
                ->first();

        if (! $payment) {
            return response()->json(['status' => false, 'message' => 'Payment not found.'], 404);
        }

        return response()->json([
            'status' => true,
            'data' => [
                'reference' => $payment->reference_id,
                'state' => $payment->status,
                'message' => $this->failMessage($payment),
                'subscription' => $payment->status === 'paid'
                    ? $this->subscriptions->status($user)
                    : null,
            ],
        ]);
    }

    /** The user's payment still waiting for an answer, if any. */
    private function openPayment(int $userId): ?Payment
    {
        return Payment::where('user_id', $userId)
            ->where('status', 'pending')
            ->where('created_at', '>=', now()->subMinutes(self::PENDING_WINDOW_MINUTES))
            ->latest('id')
            ->first();
    }

    /** User-facing reason for a failed payment (null otherwise). */
    private function failMessage(Payment $payment): ?string
    {
        if ($payment->status !== 'failed') {
            return null;
        }

        // The note starts with the reason ("Wrong PIN… · code 5205 · android").
        $note = (string) $payment->note;

        return match (true) {
            Str::startsWith($note, 'Expired') => 'The payment request expired. Please try again.',
            Str::startsWith($note, 'Declined') => 'The payment was cancelled or declined. Please try again.',
            default => Str::before($note, ' · ') ?: 'Payment could not be completed. Please try again.',
        };
    }

    /**
     * Charges the phone and settles the payment.
     * Returns ['state' => paid|pending|failed, 'message' => string].
     */
    private function charge(Request $request, Payment $payment, string $phone, Plan $plan): array
    {
        try {
            $result = $this->waafi->pay(
                $phone,
                (float) $plan->price,
                Config::appName() . ' Plus - ' . $plan->name,
                $payment->reference_id,
            );
        } catch (Throwable $e) {
            // Unknown: leave pending. The webhook or the expiry job settles it.
            Log::error('[SUBSCRIPTION] Charge crashed', [
                'payment_id' => $payment->id,
                'error' => $e->getMessage(),
            ]);

            return ['state' => 'pending', 'message' => 'No answer from the payment service.'];
        }

        // Approved: mark paid + give premium (the webhook may have done it already).
        if ($result['success']) {
            try {
                $this->payments->markPaid($payment, $result['transaction_id'], $this->paymentNote('Approved', null, $request));
            } catch (Throwable $e) {
                // Stays pending: the webhook retries and will settle it.
                Log::critical('[SUBSCRIPTION] Approved but saving failed', [
                    'payment_id' => $payment->id,
                    'reference_id' => $payment->reference_id,
                    'error' => $e->getMessage(),
                ]);

                return ['state' => 'pending', 'message' => 'Payment received, still saving.'];
            }

            return ['state' => 'paid', 'message' => 'Approved'];
        }

        // No answer (timeout): leave pending. The webhook or the expiry job settles it.
        if ($result['pending']) {
            Payment::whereKey($payment->id)->where('status', 'pending')
                ->update(['note' => $this->paymentNote('Waiting: ' . $result['message'], null, $request)]);

            return ['state' => 'pending', 'message' => $result['message']];
        }

        // Declined.
        $this->payments->markFailed($payment, $this->paymentNote($result['message'], $result['code'] ?? null, $request));

        return ['state' => 'failed', 'message' => $result['message']];
    }

    /** "Wrong PIN… · code 5205 · android · v1.4.2" */
    private function paymentNote(string $result, ?string $code, Request $request): string
    {
        $parts = [$result];

        if ($code) {
            $parts[] = "code {$code}";
        }
        // Extra details from the app: only plain text is used (never crash
        // here, it runs after the answer was sent and decides the status).
        $platform = $request->input('platform');
        $version  = $request->input('app_version');
        if (is_string($platform) && $platform !== '') {
            $parts[] = Str::limit($platform, 20, '');
        }
        if (is_string($version) && $version !== '') {
            $parts[] = 'v' . Str::limit($version, 20, '');
        }

        return Str::limit(implode(' · ', $parts), 250);
    }
}
