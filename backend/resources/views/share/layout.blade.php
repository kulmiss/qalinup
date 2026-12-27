{{--
    Shared-link page (/s, /p, /u). Each page passes:
    $title, $description, $url (canonical), $image (preview picture),
    $imageAlt, $ogType, $path (path + query the app opens), $brand,
    $package (Android app id), $storeUrl, $openLabel
--}}
@php
    // Play Store link that remembers what was shared: after installing,
    // the app reads "referrer" on first launch and opens this same page.
    $storeLink = $storeUrl
        ? $storeUrl . (str_contains($storeUrl, '?') ? '&' : '?') . 'referrer=' . rawurlencode(ltrim($path, '/'))
        : null;
@endphp
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title }}</title>
    <meta name="description" content="{{ $description }}">
    <meta name="theme-color" content="#0A092D">
    <link rel="canonical" href="{{ $url }}">

    {{-- Rich previews: WhatsApp, Facebook, Telegram, Messenger, X, … --}}
    <meta property="og:type" content="{{ $ogType ?? 'article' }}">
    <meta property="og:site_name" content="{{ $brand }}">
    <meta property="og:locale" content="en_US">
    <meta property="og:title" content="{{ $title }}">
    <meta property="og:description" content="{{ $description }}">
    <meta property="og:url" content="{{ $url }}">
    <meta property="og:image" content="{{ $image }}">
    <meta property="og:image:secure_url" content="{{ $image }}">
    <meta property="og:image:type" content="image/jpeg">
    <meta property="og:image:width" content="1200">
    <meta property="og:image:height" content="630">
    <meta property="og:image:alt" content="{{ $imageAlt ?? $title }}">

    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:title" content="{{ $title }}">
    <meta name="twitter:description" content="{{ $description }}">
    <meta name="twitter:image" content="{{ $image }}">

    {{-- Android: lets apps and Chrome offer "Open in app" --}}
    <meta property="al:android:url" content="{{ url($path) }}">
    <meta property="al:android:package" content="{{ $package }}">
    <meta property="al:android:app_name" content="{{ $brand }}">
    <meta property="al:web:should_fallback" content="true">

    <style>
        :root {
            --bg: #F6F7FB; --card: #fff; --text: #282E3E; --sub: #586380;
            --line: #E3E6F0; --accent: #4255FF;
        }
        @media (prefers-color-scheme: dark) {
            :root { --bg: #0A092D; --card: #2E3856; --text: #fff; --sub: #B6BAD4; --line: #2E3856; }
        }
        * { box-sizing: border-box; }
        body {
            margin: 0; background: var(--bg); color: var(--text);
            font-family: -apple-system, "Segoe UI", Roboto, sans-serif;
        }
        .wrap { max-width: 560px; margin: 0 auto; padding: 20px 16px 32px; }
        .hero {
            width: 100%; aspect-ratio: 1200 / 630; display: block;
            border-radius: 18px; object-fit: cover; background: #0A092D;
            box-shadow: 0 10px 30px rgba(10, 9, 45, .25);
        }
        .card {
            background: var(--card); border: 1.5px solid var(--line);
            border-radius: 14px; padding: 16px; margin-top: 14px;
        }
        h1 { font-size: 24px; margin: 18px 0 4px; line-height: 1.25; }
        .meta { color: var(--sub); font-size: 14px; }
        .muted { color: var(--sub); }
        .cta {
            display: block; margin: 22px 0 0; padding: 15px; text-align: center;
            background: var(--accent); color: #fff; border-radius: 14px;
            font-weight: 800; font-size: 16px; text-decoration: none;
        }
        .cta.outline {
            margin-top: 10px; background: transparent; color: var(--text);
            border: 2px solid var(--line);
        }
        .brand { text-align: center; color: var(--sub); margin-top: 16px; font-size: 14px; }
        @yield('style')
    </style>
</head>

<body>
    <main class="wrap">
        <img class="hero" src="{{ $image }}" alt="{{ $imageAlt ?? $title }}" width="1200" height="630">

        @yield('content')

        <a id="open" class="cta" href="{{ url($path) }}">{{ $openLabel ?? 'Open in the app' }}</a>
        @if ($storeLink)
            <a class="cta outline" href="{{ $storeLink }}">Get {{ $brand }} free</a>
        @endif
        <div class="brand">Study smarter with flashcards and your classmates</div>
    </main>

    <script>
        // Android: "Open" hands the link (with ?play=… etc.) straight to the
        // app, or to the Play Store when the app isn't installed.
        (function () {
            if (!/Android/i.test(navigator.userAgent)) return;
            var store = @json($storeLink ?? '');
            var path = @json(ltrim($path, '/'));
            document.getElementById('open').href =
                'intent://' + location.host + '/' + path +
                '#Intent;scheme=https;package=' + @json($package) + ';' +
                (store ? 'S.browser_fallback_url=' + encodeURIComponent(store) + ';' : '') +
                'end';
        })();
    </script>
</body>

</html>
