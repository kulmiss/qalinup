<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title }}</title>
    <meta name="description" content="{{ $description }}">

    {{-- Rich previews in WhatsApp, Facebook, Telegram, X, … --}}
    <meta property="og:type" content="article">
    <meta property="og:site_name" content="Ilays">
    <meta property="og:title" content="{{ $title }}">
    <meta property="og:description" content="{{ $description }}">
    <meta property="og:url" content="{{ $url }}">
    @if ($image)
    <meta property="og:image" content="{{ $image }}">
    <meta name="twitter:card" content="summary_large_image">
    @else
    <meta name="twitter:card" content="summary">
    @endif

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
            overflow: hidden;
        }

        .head {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 14px;
        }

        .avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            object-fit: cover;
            background: #E3E6F0;
        }

        .name {
            font-weight: 800;
        }

        .time {
            color: #586380;
            font-size: 13px;
        }

        .body {
            padding: 0 14px 14px;
            font-size: 16px;
            line-height: 1.5;
            white-space: pre-line;
        }

        .img {
            width: 100%;
            display: block;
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

            .time,
            .brand {
                color: #B6BAD4;
            }
        }
    </style>
</head>

<body>
    <div class="wrap">
        <div class="card">
            <div class="head">
                @if ($post->user?->photo)
                <img class="avatar" src="{{ $post->user->photo }}" alt="">
                @else
                <div class="avatar"></div>
                @endif
                <div>
                    <div class="name">{{ $name }}</div>
                    <div class="time">{{ $post->created_at?->diffForHumans() }}</div>
                </div>
            </div>

            @if (trim((string) $post->body) !== '')
            <div class="body">{{ $post->body }}</div>
            @endif

            @foreach ($post->images as $img)
            <img class="img" src="{{ url('storage/' . $img->path) }}" alt="">
            @endforeach
        </div>

        <a class="cta" href="{{ $storeUrl }}">Get Ilays to see more</a>
        <div class="brand">Study smarter with flashcards and your classmates</div>
    </div>
</body>

</html>