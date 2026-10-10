<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\Payment;
use App\Models\Plan;
use App\Models\User;
use App\Models\UserNotification;
use App\Services\PushService;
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
        private PushService $push,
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

        $payment = Payment::create([
            'user_id' => $user->id,
            'plan_id' => $plan->id,
            'phone' => $phone,
            'amount' => $plan->price, // price from the server, never the app
        ]);

        $result = $this->waafi->pay($phone, (float) $plan->price, Config::appName() . ' Plus - ' . $plan->name);

        if (! $result['success']) {
            $payment->update([
                'status' => 'failed',
                'note' => $this->paymentNote($result['message'], $result['code'] ?? null, $request),
            ]);

            return response()->json([
                'status' => false,
                'message' => $result['message'],
            ]);
        }

        $payment->update([
            'status' => 'paid',
            'transaction_id' => $result['transaction_id'],
            'note' => $this->paymentNote('Approved', null, $request),
        ]);

        if (! $user->phone) {
            $user->forceFill(['phone' => $phone])->save();
        }

        $this->subscriptions->activate($user, $plan, $plan->days, paymentId: $payment->id);

        $this->notifyActivated($user->fresh(), $plan);

        return response()->json([
            'status' => true,
            'message' => 'Welcome to ' . Config::appName() . ' Plus!',
            'data' => $this->subscriptions->status($user),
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

    /**
     * In-app notification + push. Never breaks the payment response:
     * the money is already taken and premium is already active.
     */
    private function notifyActivated(User $user, Plan $plan): void
    {
        try {
            UserNotification::create([
                'user_id' => $user->id,
                'type' => 'premium_activated',
            ]);
        } catch (Throwable $e) {
            Log::warning('[SUBSCRIPTION] Notification create failed', [
                'user_id' => $user->id,
                'error' => $e->getMessage(),
            ]);
        }

        $until = $user->premium_until?->format('j M Y');

        $this->push->toUser(
            $user->id,
            'Welcome to ' . Config::appName() . ' Plus! 🎉',
            "Your {$plan->name} plan is active" . ($until ? " until {$until}." : '.'),
            [
                'type' => 'premium_activated',
                'premium_until' => $user->premium_until?->toIso8601String() ?? '',
            ],
        );
    }
}
