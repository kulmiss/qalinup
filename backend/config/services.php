<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Mailgun, Postmark, AWS and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
    */

    'postmark' => [
        'token' => env('POSTMARK_TOKEN'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    'resend' => [
        'key' => env('RESEND_KEY'),
    ],

    'slack' => [
        'notifications' => [
            'bot_user_oauth_token' => env('SLACK_BOT_USER_OAUTH_TOKEN'),
            'channel' => env('SLACK_BOT_USER_DEFAULT_CHANNEL'),
        ],
    ],

    'waafi' => [
        'merchant_uid' => env('WAAFI_MERCHANT_UID'),
        'api_user_id' => env('WAAFI_API_USER_ID'),
        'api_key' => env('WAAFI_API_KEY'),
        'base_url' => env('WAAFI_BASE_URL', 'https://api.waafipay.net/asm'),
        'fake' => env('WAAFI_FAKE', false), // approve everything (local testing only)

        // Webhook: HPP credentials are only used to register it (waafi:register-webhook).
        'store_id' => env('WAAFI_STORE_ID'),
        'hpp_key' => env('WAAFI_HPP_KEY'),
        'webhook_secret' => env('WAAFI_WEBHOOK_SECRET'),
    ],

    // AI cards from a photo or PDF (AiCardMaker). Without a key the feature is off.
    'anthropic' => [
        'key'     => env('ANTHROPIC_API_KEY'),
        'model'   => env('ANTHROPIC_MODEL') ?: 'claude-haiku-5-5',
        'timeout' => 60, // seconds
    ],

];
