{{-- The button in emails: opens the app, or Google Play if it isn't installed. --}}
<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="robots" content="noindex">
    <meta name="theme-color" content="#0A092D">
    <title>{{ __('emails.open.title', ['app' => $appName]) }}</title>
    <style>
        body { margin: 0; background: #F6F7FB; color: #2E3856; font-family: -apple-system, "Segoe UI", Roboto, sans-serif; }
        .card { max-width: 440px; margin: 64px auto; background: #fff; border-radius: 18px; padding: 32px 24px; text-align: center; }
        .brand { color: #4255FF; font-weight: 800; font-size: 26px; margin-bottom: 10px; }
        p { line-height: 1.6; color: #586380; margin: 0 0 22px; }
        .btn { display: block; padding: 15px; border-radius: 14px; font-weight: 800; font-size: 16px; text-decoration: none; margin-top: 10px; }
        .main { background: #4255FF; color: #fff; }
        .store { border: 2px solid #E3E6F0; color: #2E3856; }
    </style>
</head>
<body>
    <main class="card">
        <div class="brand" role="heading" aria-level="1">{{ $appName }}</div>
        <p>{{ __('emails.open.body', ['app' => $appName]) }}</p>
        <a id="open" class="btn main" href="{{ url($path) }}">{{ __('emails.open.button', ['app' => $appName]) }}</a>
        <a class="btn store" href="{{ $storeUrl }}">{{ __('emails.open.store', ['app' => $appName]) }}</a>
    </main>

    <script>
        // Android: hand the link to the app (or Google Play if it's not
        // installed). Tried once on load, and again on the button.
        (function () {
            if (!/Android/i.test(navigator.userAgent)) return;
            var link = 'intent://' + location.host + '/' + @json($path) +
                '#Intent;scheme=https;package=' + @json($package) + ';' +
                'S.browser_fallback_url=' + encodeURIComponent(@json($storeUrl)) + ';end';
            document.getElementById('open').href = link;
            window.location.href = link;
        })();
    </script>
</body>
</html>
