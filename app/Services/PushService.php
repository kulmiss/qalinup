<?php

namespace App\Services;

use App\Models\DeviceToken;
use Illuminate\Support\Facades\Log;
use Kreait\Firebase\Messaging\AndroidConfig;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification;
use Kreait\Laravel\Firebase\Facades\Firebase;

class PushService
{
    /**
     * Send a push to every device of a user. Never throws — a failed push
     * must not break the request that triggered it.
     * $data values must be strings (FCM rule). $image: optional picture
     * URL shown big when the notification is expanded.
     */
    public function toUser(int $userId, string $title, string $body, array $data = [], ?string $image = null): void
    {
        $tokens = DeviceToken::where('user_id', $userId)->pluck('token')->all();
        if (!$tokens) {
            Log::debug('[PUSH] Skipped — user has no device tokens', ['user_id' => $userId]);
            return;
        }

        try {
            $message = CloudMessage::new()
                ->withNotification(Notification::create($title, $body, $image))
                ->withData(array_map('strval', $data))
                ->withAndroidConfig(AndroidConfig::fromArray([
                    'priority'     => 'high',
                    'notification' => [
                        'channel_id' => 'ilays_default', // same id as the app
                        'sound'      => 'default',
                    ],
                ]));

            $report = Firebase::messaging()->sendMulticast($message, $tokens);

            // Uninstalled apps / logged-out phones: forget their tokens.
            $dead = array_merge($report->invalidTokens(), $report->unknownTokens());
            if ($dead) {
                DeviceToken::whereIn('token', $dead)->delete();
            }

            // Why Firebase refused each failed token (e.g. SenderId mismatch).
            $errors = [];
            foreach ($report->failures()->getItems() as $failure) {
                $errors[] = $failure->error()?->getMessage();
            }

            $context = [
                'user_id' => $userId,
                'ok'      => $report->successes()->count(),
                'failed'  => $report->failures()->count(),
                'removed' => count($dead),
                'type'    => $data['type'] ?? null,
            ];

            if ($errors) {
                // Failures are worth seeing without debug logging turned on.
                Log::warning('[PUSH] Sent with failures', $context + ['errors' => $errors]);
            } else {
                Log::debug('[PUSH] Sent', $context);
            }
        } catch (\Throwable $e) {
            Log::warning('[PUSH] Send failed', [
                'user_id' => $userId,
                'error'   => $e->getMessage(),
            ]);
        }
    }
}