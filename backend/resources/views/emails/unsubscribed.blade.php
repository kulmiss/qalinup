<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ __('emails.unsubscribed.title') }} – {{ $appName }}</title>
    <style>
        body { font-family: system-ui, sans-serif; background: #F6F7FB; color: #2E3856; margin: 0; padding: 48px 16px; }
        .card { max-width: 480px; margin: 0 auto; background: #fff; border-radius: 18px; padding: 32px 28px; text-align: center; }
        .brand { color: #4255FF; font-weight: 800; font-size: 20px; margin-bottom: 18px; }
        h1 { font-size: 22px; margin: 0 0 12px; color: #0A092D; }
        p { line-height: 1.6; margin: 0; }
    </style>
</head>
<body>
    <div class="card">
        <div class="brand">{{ $appName }}</div>
        <h1>✓ {{ __('emails.unsubscribed.title') }}</h1>
        <p>{{ __('emails.unsubscribed.body', ['app' => $appName]) }}</p>
    </div>
</body>
</html>
