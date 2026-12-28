@extends('site.layout')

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

@section('full-title', $title)
@section('description', $description)

@section('head')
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
@endsection

@section('nav')
    <a href="/#review">{{ app()->getLocale() === 'so' ? 'Sida uu u shaqeeyo' : 'How it works' }}</a>
    <a href="/#plus">Plus</a>
@endsection

@section('frame-style')
    .share { background: linear-gradient(var(--brand) 210px, transparent 0); padding: 28px 16px 56px; }
    .share > * { max-width: 600px; margin-inline: auto; }
    .hero { width: 100%; aspect-ratio: 1200 / 630; border-radius: 32px; object-fit: cover; background: #0a092d; box-shadow: 0 24px 50px -18px #0a092d99; }
    .card { background: var(--card); border: 1px solid var(--line); border-radius: 28px; padding: 20px 24px; margin-top: 14px; }
    h1 { font-size: 1.875rem; margin-top: 26px; }
    .meta { color: var(--sub); margin-top: 4px; }
    .muted { color: var(--sub); }
    .cta { display: flex; min-height: 58px; align-items: center; justify-content: center; padding: 14px; margin-top: 24px; background: #4255ff; color: #fff; border-radius: 18px; font-weight: 800; font-size: 1.125rem; text-align: center; text-decoration: none; }
    .cta.outline { margin-top: 12px; background: var(--sun); color: #15143a; }
    .brand { text-align: center; color: var(--sub); margin-top: 18px; }
@endsection

@section('main')
    <main class="share">
        <img class="hero" src="{{ $image }}" alt="{{ $imageAlt ?? $title }}" width="1200" height="630">

        <div>
            @yield('content')

            <a id="open" class="cta" href="{{ url($path) }}">{{ $openLabel ?? 'Open in the app' }}</a>
            @if ($storeLink)
                <a class="cta outline" href="{{ $storeLink }}">Get {{ $brand }} free</a>
            @endif
            <div class="brand">Study smarter with flashcards and your classmates</div>
        </div>
    </main>
@endsection

@section('scripts')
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
@endsection
