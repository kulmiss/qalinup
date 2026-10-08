<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title }}</title>
    <meta name="description" content="{{ $description }}">

    <meta property="og:type" content="article">
    <meta property="og:site_name" content="Ilays">
    <meta property="og:title" content="{{ $title }}">
    <meta property="og:description" content="{{ $description }}">
    <meta property="og:url" content="{{ $url }}">
    <meta name="twitter:card" content="summary">

    <style>
        body { margin: 0; background: #F6F7FB; color: #282E3E;
               font-family: -apple-system, Segoe UI, Roboto, sans-serif; }
        .wrap { max-width: 560px; margin: 0 auto; padding: 24px 16px; }
        h1 { font-size: 24px; margin: 0 0 6px; }
        .meta { color: #586380; font-size: 14px; margin-bottom: 18px; }
        .card { background: #fff; border: 1.5px solid #E3E6F0; border-radius: 12px;
                padding: 16px; margin-bottom: 10px; }
        .term { font-weight: 800; margin-bottom: 6px; }
        .def { color: #586380; line-height: 1.5; }
        .cta { display: block; margin: 20px 0 0; padding: 14px; text-align: center;
               background: #4255FF; color: #fff; border-radius: 12px;
               font-weight: 700; text-decoration: none; }
        .cta.outline { margin-top: 10px; background: transparent; color: #282E3E;
                       border: 2px solid #E3E6F0; }
        .brand { text-align: center; color: #586380; margin-top: 14px; font-size: 14px; }

        @media (prefers-color-scheme: dark) {
            body { background: #0A092D; color: #fff; }
            .card { background: #2E3856; border-color: #2E3856; }
            .meta, .def, .brand { color: #B6BAD4; }
            .cta.outline { color: #fff; border-color: #2E3856; }
        }
    </style>
</head>

<body>
    <div class="wrap">
        <h1>{{ $set->title }}</h1>
        <div class="meta">{{ $count }} cards · by {{ $name }}</div>

        @foreach ($preview as $c)
        <div class="card">
            <div class="term">{{ $c->term }}</div>
            <div class="def">{{ $c->definition }}</div>
        </div>
        @endforeach

        <a id="open" class="cta" href="{{ $url }}">Study in the app</a>
        @if ($storeUrl)
        <a class="cta outline" href="{{ $storeUrl }}">Get Ilays</a>
        @endif
        <div class="brand">Study smarter with flashcards and your classmates</div>
    </div>

    <script>
        if (/Android/i.test(navigator.userAgent)) {
            var store = @json($storeUrl ?? '');
            document.getElementById('open').href =
                'intent://ilays.kulmiss.com/{{ $path }}#Intent;scheme=https;' +
                'package=com.kulmis.ilays;' +
                (store ? 'S.browser_fallback_url=' + encodeURIComponent(store) + ';' : '') +
                'end';
        }
    </script>
</body>

</html>