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
     * Returns ['success' => bool, 'transaction_id' => ?string, 'message' => string, 'code' => ?string]
     */
    public function pay(string $phone, float $amount, string $description): array
    {
        $referenceId = 'REF-' . Str::upper(Str::random(16));
        $log = ['reference_id' => $referenceId, 'phone' => '***' . substr($phone, -3), 'amount' => $amount];

        // Local testing without real money.
        if (config('services.waafi.fake') && app()->isLocal()) {
            return $this->approved('TEST-' . $referenceId);
        }

        try {
            $response = Http::timeout(60)->connectTimeout(15)->post(config('services.waafi.base_url'), [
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
                        'invoiceId' => 'INV-' . Str::upper(Str::random(16)),
                        'amount' => number_format($amount, 2, '.', ''),
                        'currency' => 'USD',
                        'description' => $description,
                    ],
                ],
            ]);
        } catch (Throwable $e) {
            Log::error('[WAAFI] Connection failed', $log + ['error' => $e->getMessage()]);

            return $this->declined('Could not reach the payment service. Please try again.');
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

    private function approved(string $transactionId): array
    {
        return ['success' => true, 'transaction_id' => $transactionId, 'message' => 'Approved', 'code' => '2001'];
    }

    private function declined(string $message, ?string $code = null): array
    {
        return ['success' => false, 'transaction_id' => null, 'message' => $message, 'code' => $code];
    }
}
