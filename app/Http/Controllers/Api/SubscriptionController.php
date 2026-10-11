<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\Payment;
use App\Models\Plan;
use App\Services\PaymentService;
use App\Services\SubscriptionService;
use App\Services\WaafiService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Throwable;

class SubscriptionController extends Controller
{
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
        $trial = $this->subscriptions->canUseTrial($request->user());

        $plans = Plan::where('is_active', true)->orderBy('price')->get()
            ->map(fn(Plan $plan) => [
                'id' => $plan->id,
                'name' => $plan->name,
                'price' => $plan->price,
                'days' => $plan->days,
                'trial_days' => $trial ? $plan->trial_days : 0,
            ]);

        return response()->json([
            'status' => true,
            'message' => 'Plans fetched successfully',
            'data' => $plans,
        ]);
    }

    // POST /subscription/trial  { plan_id }
    public function trial(Request $request)
    {
        $request->validate(['plan_id' => 'required|exists:plans,id']);

        $user = $request->user();
        $plan = Plan::findOrFail($request->plan_id);

        if ($plan->trial_days < 1 || ! $this->subscriptions->canUseTrial($user)) {
            return response()->json([
                'status' => false,
                'message' => 'Free trial is not available.',
            ]);
        }

        $this->subscriptions->activate($user, $plan, $plan->trial_days, isTrial: true);

        return response()->json([
            'status' => true,
            'message' => 'Trial started',
            'data' => $this->subscriptions->status($user),
        ]);
    }

    // POST /subscription/subscribe  { plan_id, phone?, platform?, app_version? }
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
            'plan_id' => 'required|exists:plans,id',
            'phone' => [
                Rule::requiredIf(! $user->phone),
                'nullable',
                'regex:/^[679]\d{8}$/',
                Rule::unique('users', 'phone')->ignore($user->id),
            ],
        ], [
            'phone.required' => 'Enter your phone number.',
            'phone.regex' => 'Enter a valid number, e.g. 61xxxxxxx.',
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

        // The charge waits up to 60s for the user's PIN. Keep running past the
        // host's 30s limit, and even if the app closes, so the result is saved.
        if (function_exists('set_time_limit')) {
            @set_time_limit(120);
        }
        ignore_user_abort(true);

        // 1. Save as pending with our reference. The webhook uses it to find this row.
        $payment = Payment::create([
            'user_id' => $user->id,
            'plan_id' => $plan->id,
            'phone' => $phone,
            'amount' => $plan->price, // price from the server, never the app
            'status' => 'pending',
            'reference_id' => 'REF-' . Str::upper(Str::random(16)),
        ]);

        // 2. Charge.
        $result = $this->waafi->pay(
            $phone,
            (float) $plan->price,
            Config::appName() . ' Plus - ' . $plan->name,
            $payment->reference_id,
        );

        // 3a. Approved: mark paid + give premium (the webhook may have done it already).
        if ($result['success']) {
            try {
                $this->payments->markPaid($payment, $result['transaction_id'], $this->paymentNote('Approved', null, $request));
            } catch (Throwable $e) {
                // Stays pending: the webhook retries for hours and will settle it.
                Log::critical('[SUBSCRIPTION] Approved but saving failed', [
                    'payment_id' => $payment->id,
                    'reference_id' => $payment->reference_id,
                    'error' => $e->getMessage(),
                ]);

                return response()->json([
                    'status' => false,
                    'message' => 'Your payment was received. Plus will turn on in a few minutes.',
                ]);
            }

            return response()->json([
                'status' => true,
                'message' => 'Welcome to ' . Config::appName() . ' Plus!',
                'data' => $this->subscriptions->status($user),
            ]);
        }

        // 3b. No answer (timeout): leave pending. The webhook or the expiry job settles it.
        if ($result['pending']) {
            Payment::whereKey($payment->id)->where('status', 'pending')
                ->update(['note' => $this->paymentNote('Waiting: ' . $result['message'], null, $request)]);

            return response()->json([
                'status' => false,
                'pending' => true,
                'message' => "We haven't got the payment result yet. If you approved it, Plus will turn on automatically in a few minutes.",
            ]);
        }

        // 3c. Declined.
        $this->payments->markFailed($payment, $this->paymentNote($result['message'], $result['code'] ?? null, $request));

        return response()->json([
            'status' => false,
            'message' => $result['message'],
        ]);
    }

    /** "Wrong PIN… · code 5205 · android · v1.4.2" */
    private function paymentNote(string $result, ?string $code, Request $request): string
    {
        $parts = [$result];

        if ($code) {
            $parts[] = "code {$code}";
        }
        if ($request->filled('platform')) {
            $parts[] = Str::limit((string) $request->platform, 20, '');
        }
        if ($request->filled('app_version')) {
            $parts[] = 'v' . Str::limit((string) $request->app_version, 20, '');
        }

        return Str::limit(implode(' · ', $parts), 250);
    }
}
