<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title }}</title>
    <meta name="description" content="{{ $description }}">
    <meta name="theme-color" content="#4255FF">
    <link rel="canonical" href="{{ $url }}">

    @php
        // Previews look empty without an image: fall back to the app logo.
        $ogImage = $image ?: asset('images/og-default.png');
    @endphp

    {{-- Rich previews in WhatsApp, Facebook, Telegram, X, … --}}
    <meta property="og:type" content="profile">
    <meta property="og:site_name" content="Ilays">
    <meta property="og:locale" content="en_US">
    <meta property="og:title" content="{{ $title }}">
    <meta property="og:description" content="{{ $description }}">
    <meta property="og:url" content="{{ $url }}">
    <meta property="og:image" content="{{ $ogImage }}">
    <meta property="og:image:secure_url" content="{{ $ogImage }}">
    <meta property="og:image:alt" content="{{ $user->name }}">
    <meta property="profile:username" content="{{ $user->name }}">

    {{-- X / Twitter --}}
    <meta name="twitter:card" content="summary">
    <meta name="twitter:title" content="{{ $title }}">
    <meta name="twitter:description" content="{{ $description }}">
    <meta name="twitter:image" content="{{ $ogImage }}">

    {{-- Android: lets Chrome offer "Open in app" --}}
    <meta property="al:android:url" content="https://ilays.kulmiss.com/{{ $path }}">
    <meta property="al:android:package" content="com.kulmis.ilays">
    <meta property="al:android:app_name" content="Ilays">

    <style>
        body {
            margin: 0;
            background: #F6F7FB;
            color: #282E3E;
            font-family: -apple-system, Segoe UI, Roboto, sans-serif;
        }

        .wrap {
            max-width: 560px;
            margin: 0 auto;
            padding: 24px 16px;
        }

        .card {
            background: #fff;
            border: 1.5px solid #E3E6F0;
            border-radius: 12px;
            padding: 20px;
        }

        .head {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .avatar {
            width: 76px;
            height: 76px;
            border-radius: 50%;
            object-fit: cover;
            background: #4255FF;
            color: #fff;
            font-size: 30px;
            font-weight: 800;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }

        .name {
            font-size: 22px;
            font-weight: 800;
        }

        .badge {
            display: inline-block;
            margin-top: 6px;
            padding: 3px 10px;
            border-radius: 8px;
            background: rgba(66, 85, 255, .12);
            color: #4255FF;
            font-size: 12px;
            font-weight: 700;
        }

        .desc {
            margin: 16px 0 0;
            color: #586380;
            line-height: 1.5;
        }

        .cta {
            display: block;
            margin: 20px 0 0;
            padding: 14px;
            text-align: center;
            background: #4255FF;
            color: #fff;
            border-radius: 12px;
            font-weight: 700;
            text-decoration: none;
        }

        .cta.outline {
            margin-top: 10px;
            background: transparent;
            color: #282E3E;
            border: 2px solid #E3E6F0;
        }

        .brand {
            text-align: center;
            color: #586380;
            margin-top: 14px;
            font-size: 14px;
        }

        @media (prefers-color-scheme: dark) {
            body {
                background: #0A092D;
                color: #fff;
            }

            .card {
                background: #2E3856;
                border-color: #2E3856;
            }

            .desc,
            .brand {
                color: #B6BAD4;
            }

            .cta.outline {
                color: #fff;
                border-color: #2E3856;
            }
        }
    </style>
</head>

<body>
    <div class="wrap">
        <div class="card">
            <div class="head">
                @if ($image)
                <img class="avatar" src="{{ $image }}" alt="">
                @else
                <div class="avatar">{{ Str::upper(Str::substr($user->name, 0, 1)) }}</div>
                @endif
                <div>
                    <div class="name">{{ $user->name }}</div>
                    <div class="badge">Ilays profile</div>
                </div>
            </div>

            <p class="desc">{{ $description }}</p>
        </div>

        <a id="open" class="cta" href="{{ $url }}">Open in app</a>
        @if ($storeUrl)
        <a class="cta outline" href="{{ $storeUrl }}">Get Ilays</a>
        @endif
        <div class="brand">Study smarter with flashcards and your classmates</div>
    </div>

    <script>
        // On Android, "Open in app" hands the link straight to the app
        // (or the Play Store if it isn't installed).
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