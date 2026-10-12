<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use Throwable;

class WaafiService
{
    private const MESSAGES = [
        '5310' => 'Payment was cancelled. Approve the request on your phone to continue.',
        '5205' => 'Wrong PIN. Please try again.',
        '5204' => 'Not enough balance. Add funds to your wallet and try again.',
        '5206' => 'Not enough balance. Add funds to your wallet and try again.',
        'E10205' => 'Not enough balance. Add funds to your wallet and try again.',
        '5105' => 'This number is not registered for mobile payments.',
        '5027' => 'No payment account found for this number.',
    ];

    /**
     * Charge a phone number (e.g. 615123456).
     *
     * Returns ['success' => bool, 'pending' => bool, 'transaction_id' => ?string, 'message' => string, 'code' => ?string]
     * pending = we don't know the result (timeout / gateway down). The webhook settles it later.
     */
    public function pay(string $phone, float $amount, string $description, string $referenceId): array
    {
        $log = ['reference_id' => $referenceId, 'phone' => '***' . substr($phone, -3), 'amount' => $amount];

        // Local testing without real money.
        if (config('services.waafi.fake') && app()->isLocal()) {
            return $this->approved('TEST-' . $referenceId);
        }

        try {
            $response = Http::timeout(90)->connectTimeout(15)->post(config('services.waafi.base_url'), [
                'schemaVersion' => '1.0',
                'requestId' => 'req_' . now()->format('YmdHis') . '_' . Str::random(12),
                'timestamp' => (string) time(),
                'channelName' => 'WEB',
                'serviceName' => 'API_PURCHASE',
                'serviceParams' => [
                    'merchantUid' => config('services.waafi.merchant_uid'),
                    'apiUserId' => config('services.waafi.api_user_id'),
                    'apiKey' => config('services.waafi.api_key'),
                    'paymentMethod' => 'MWALLET_ACCOUNT',
                    'payerInfo' => ['accountNo' => $phone],
                    'transactionInfo' => [
                        'referenceId' => $referenceId,
                        'invoiceId' => $referenceId,
                        'amount' => number_format($amount, 2, '.', ''),
                        'currency' => 'USD',
                        'description' => $description,
                    ],
                ],
            ]);
        } catch (Throwable $e) {
            // Timed out or lost connection: the user may still approve on the phone.
            Log::warning('[WAAFI] No answer, left pending', $log + ['error' => $e->getMessage()]);

            return $this->unknown('No answer from the payment service.');
        }

        if ($response->serverError()) {
            Log::warning('[WAAFI] Gateway error, left pending', $log + ['status' => $response->status()]);

            return $this->unknown('http ' . $response->status());
        }

        if (! $response->successful()) {
            Log::error('[WAAFI] HTTP error', $log + ['status' => $response->status()]);

            return $this->declined('The payment service is unavailable. Please try again.', 'http ' . $response->status());
        }

        // Never log $response->body(): it can echo back the API key.
        $code = (string) $response->json('responseCode');
        $errorCode = (string) $response->json('errorCode');
        $state = strtoupper((string) $response->json('params.state'));

        if ($code === '2001' && $state === 'APPROVED') {
            $transactionId = $response->json('params.transactionId') ?? $referenceId;
            Log::info('[WAAFI] Approved', $log + ['transaction_id' => $transactionId]);

            return $this->approved((string) $transactionId);
        }

        Log::warning('[WAAFI] Declined', $log + ['code' => $code, 'error_code' => $errorCode]);

        return $this->declined(
            self::MESSAGES[$code] ?? self::MESSAGES[$errorCode] ?? 'Payment could not be completed. Please try again.',
            $code ?: $errorCode,
        );
    }

    /**
     * Register our webhook URL with Waafi (one time). Uses the HPP credentials.
     * params.secret in the result is the signing secret.
     */
    public function registerWebhook(string $url): array
    {
        $response = Http::timeout(30)->post(config('services.waafi.base_url'), [
            'schemaVersion' => '1.0',
            'requestId' => (string) Str::uuid(),
            'timestamp' => (string) time(),
            'channelName' => 'WEB',
            'serviceName' => 'WEBHOOK_REGISTER',
            'serviceParams' => [
                'merchantUid' => config('services.waafi.merchant_uid'),
                'storeId' => config('services.waafi.store_id'),
                'hppKey' => config('services.waafi.hpp_key'),
                'url' => $url,
                'description' => config('app.name') . ' payments',
            ],
        ]);

        return [
            'ok' => (string) $response->json('responseCode') === '2001',
            'message' => (string) $response->json('responseMsg'),
            'params' => (array) $response->json('params'),
        ];
    }

    private function approved(string $transactionId): array
    {
        return ['success' => true, 'pending' => false, 'transaction_id' => $transactionId, 'message' => 'Approved', 'code' => '2001'];
    }

    private function declined(string $message, ?string $code = null): array
    {
        return ['success' => false, 'pending' => false, 'transaction_id' => null, 'message' => $message, 'code' => $code];
    }

    private function unknown(string $message): array
    {
        return ['success' => false, 'pending' => true, 'transaction_id' => null, 'message' => $message, 'code' => null];
    }
}
