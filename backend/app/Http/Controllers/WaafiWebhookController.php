<?php

namespace App\Http\Controllers;

use App\Models\Payment;
use App\Services\PaymentService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * POST /api/waafi/webhook
 *
 * Waafi calls this after every purchase (approved or declined) and retries
 * for hours if we don't answer 200. It settles any payment the app request
 * didn't finish (timeout, server crash, app closed).
 */
class WaafiWebhookController extends Controller
{
    public function __construct(private PaymentService $payments) {}

    public function __invoke(Request $request)
    {
        $signature = (string) $request->header('X-Webhook-Signature');

        // Registration test ping: unsigned, must get 200 within 1 second.
        if ($signature === '') {
            return response('ok', 200);
        }

        $secret = (string) config('services.waafi.webhook_secret');
        if ($secret === '') {
            Log::error('[WAAFI WEBHOOK] WAAFI_WEBHOOK_SECRET is not set');

            return response('not configured', 500); // Waafi will retry later
        }

        $timestamp = (string) $request->header('X-Webhook-Timestamp');
        $eventId = (string) $request->header('X-Webhook-Event-Id');
        $expected = hash_hmac('sha256', "{$timestamp}.{$eventId}." . $request->getContent(), $secret);

        if (! hash_equals($expected, strtolower($signature))) {
            Log::warning('[WAAFI WEBHOOK] Bad signature', ['event_id' => $eventId, 'ip' => $request->ip()]);

            return response('bad signature', 401);
        }

        if (abs(time() - (int) $timestamp) > 300) {
            Log::warning('[WAAFI WEBHOOK] Old timestamp', ['event_id' => $eventId]);

            return response('expired', 401);
        }

        // Signed by Waafi, but still only text/numbers are accepted.
        $text = fn (string $key) => is_scalar($v = $request->input($key)) ? (string) $v : '';
        $event = $text('event');
        $referenceId = $text('payment.reference_id');
        $status = strtoupper($text('payment.status'));
        $transactionId = $text('payment.transaction_id');
        $amount = is_numeric($v = $request->input('payment.amount')) ? (float) $v : 0.0;

        $log = ['event_id' => $eventId, 'event' => $event, 'reference_id' => $referenceId, 'status' => $status];

        // Same merchant account can serve other apps: ignore what isn't ours.
        $payment = $referenceId !== '' ? Payment::where('reference_id', $referenceId)->first() : null;
        if (! $payment) {
            Log::info('[WAAFI WEBHOOK] No matching payment, ignored', $log);

            return response('ok', 200);
        }

        try {
            if ($event === 'authorization' && $status === 'APPROVED') {
                if (abs($amount - (float) $payment->amount) > 0.01) {
                    Log::critical('[WAAFI WEBHOOK] Amount mismatch, not activated', $log + [
                        'paid' => $amount,
                        'expected' => (float) $payment->amount,
                    ]);

                    return response('ok', 200);
                }

                $activated = $this->payments->markPaid($payment, $transactionId, 'Approved (confirmed by webhook)');
                Log::info('[WAAFI WEBHOOK] Approved', $log + ['activated_now' => $activated]);
            } elseif ($event === 'declined') {
                $this->payments->markFailed($payment, 'Declined: ' . strtolower($status) . ' (webhook)');
                Log::info('[WAAFI WEBHOOK] Declined', $log);
            } else {
                // void / refund: logged only, premium is not removed automatically.
                Log::warning('[WAAFI WEBHOOK] Unhandled event', $log);
            }
        } catch (Throwable $e) {
            Log::critical('[WAAFI WEBHOOK] Processing failed, Waafi will retry', $log + ['error' => $e->getMessage()]);

            return response('error', 500);
        }

        return response('ok', 200);
    }
}
