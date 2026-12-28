{{-- The button in emails: opens the app, or Google Play if it isn't installed. --}}
@extends('site.card')

@section('full-title', __('emails.open.title', ['app' => $appName]))

@section('head')
    <meta name="robots" content="noindex">
@endsection

@section('content')
    <h1>{{ $appName }}</h1>
    <p>{{ __('emails.open.body', ['app' => $appName]) }}</p>
    <a id="open" class="btn main" href="{{ url($path) }}">{{ __('emails.open.button', ['app' => $appName]) }}</a>
    <a class="btn store" href="{{ $storeUrl }}">{{ __('emails.open.store', ['app' => $appName]) }}</a>
@endsection

@section('scripts')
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
@endsection
