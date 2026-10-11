<?php

namespace App\Console\Commands;

use App\Services\WaafiService;
use Illuminate\Console\Command;

/**
 * One time: tell Waafi where to send payment webhooks.
 *
 *   php artisan waafi:register-webhook
 *   php artisan waafi:register-webhook https://ilays.kulmiss.com/api/waafi/webhook
 *
 * Deploy the webhook route BEFORE running this: Waafi pings the URL and
 * refuses to register it unless it answers 200.
 */
class RegisterWaafiWebhook extends Command
{
    protected $signature = 'waafi:register-webhook {url? : Defaults to APP_URL/api/waafi/webhook}';

    protected $description = 'Register the payment webhook URL with Waafi';

    public function handle(WaafiService $waafi): int
    {
        if (! config('services.waafi.store_id') || ! config('services.waafi.hpp_key')) {
            $this->error('Set WAAFI_STORE_ID and WAAFI_HPP_KEY in .env first (ask Waafi for your HPP credentials).');

            return self::FAILURE;
        }

        $url = $this->argument('url') ?: rtrim(config('app.url'), '/') . '/api/waafi/webhook';

        $result = $waafi->registerWebhook($url);

        if (! $result['ok']) {
            $this->error('Waafi refused: ' . ($result['message'] ?: 'unknown error'));

            return self::FAILURE;
        }

        $this->info("Registered: {$url}");
        $this->line('Webhook id: ' . ($result['params']['webhookId'] ?? '?'));
        $this->newLine();
        $this->warn('Put this in .env (shown only once):');
        $this->line('WAAFI_WEBHOOK_SECRET=' . ($result['params']['secret'] ?? ''));

        return self::SUCCESS;
    }
}
