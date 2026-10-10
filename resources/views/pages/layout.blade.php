<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
    <title>@yield('title') – {{ $appName }}</title>
    <style>
        /*
         * Colours come from these variables. Inside the app, HtmlViewerPage
         * overrides them with the app's light/dark theme, so the page always
         * matches. In a normal browser these defaults are used.
         */
        :root {
            --primary-color: #4255FF;
            --bg-color: #F6F7FB;
            --card-bg: #FFFFFF;
            --text-main: #1A1D28;
            --text-muted: #586380;
            --border-color: #E3E6EF;
        }

        @media (prefers-color-scheme: dark) {
            :root {
                --bg-color: #0A092D;
                --card-bg: #1A1D33;
                --text-main: #F2F3F8;
                --text-muted: #A3A8C3;
                --border-color: #2A2F4A;
            }
        }

        * {
            box-sizing: border-box;
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            margin: 0;
            padding: 16px;
            background: var(--bg-color);
            color: var(--text-main);
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
            font-size: 15px;
            line-height: 1.6;
            -webkit-font-smoothing: antialiased;
        }

        .page {
            max-width: 720px;
            margin: 0 auto;
        }

        /* ---------- Hero ---------- */
        .hero {
            position: relative;
            overflow: hidden;
            border-radius: 24px;
            padding: 26px 22px 24px;
            margin-bottom: 20px;
            background: linear-gradient(135deg, #4255FF 0%, #7B5CFF 100%);
            box-shadow: 0 12px 30px rgba(66, 85, 255, 0.28);
        }

        .hero::before,
        .hero::after {
            content: "";
            position: absolute;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.12);
        }

        .hero::before {
            width: 160px;
            height: 160px;
            right: -40px;
            top: -50px;
        }

        .hero::after {
            width: 100px;
            height: 100px;
            right: 60px;
            bottom: -50px;
            background: rgba(255, 255, 255, 0.08);
        }

        /* Divs, not h1/p, so the app's text colours don't override the white. */
        .hero-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 5px 12px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.2);
            color: #FFFFFF;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 0.4px;
            text-transform: uppercase;
        }

        .hero-title {
            position: relative;
            margin-top: 14px;
            color: #FFFFFF;
            font-size: 28px;
            font-weight: 900;
            line-height: 1.15;
            letter-spacing: -0.5px;
        }

        .hero-lead {
            position: relative;
            margin-top: 8px;
            color: rgba(255, 255, 255, 0.88);
            font-size: 15px;
        }

        /* ---------- Cards & sections ---------- */
        .card {
            background: var(--card-bg);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 18px;
            margin-bottom: 14px;
        }

        .group-label {
            margin: 26px 4px 10px;
            color: var(--text-muted);
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1px;
            text-transform: uppercase;
        }

        h2 {
            margin: 0 0 8px;
            font-size: 18px;
            font-weight: 800;
            color: var(--text-main);
        }

        p {
            margin: 0 0 10px;
            color: var(--text-muted);
        }

        p:last-child {
            margin-bottom: 0;
        }

        ul {
            margin: 0;
            padding-left: 20px;
        }

        li {
            margin-bottom: 6px;
            color: var(--text-muted);
        }

        li strong,
        p strong {
            color: var(--text-main);
        }

        a {
            color: var(--primary-color);
            font-weight: 700;
            text-decoration: none;
        }

        .muted-small {
            color: var(--text-muted);
            font-size: 13px;
            margin: 4px 4px 0;
        }

        /* ---------- Chips (table of contents) ---------- */
        .chips {
            display: flex;
            gap: 8px;
            overflow-x: auto;
            padding: 2px 2px 10px;
            margin-bottom: 6px;
            scrollbar-width: none;
        }

        .chips::-webkit-scrollbar {
            display: none;
        }

        .chip {
            flex-shrink: 0;
            padding: 8px 14px;
            border-radius: 999px;
            background: var(--card-bg);
            border: 1px solid var(--border-color);
            font-size: 13px;
            white-space: nowrap;
        }

        /* ---------- Numbered sections ---------- */
        .section {
            display: flex;
            gap: 14px;
            scroll-margin-top: 16px;
        }

        .badge {
            flex-shrink: 0;
            width: 38px;
            height: 38px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            background: color-mix(in srgb, var(--primary-color) 12%, transparent);
        }

        .section-body {
            flex: 1;
            min-width: 0;
        }

        /* ---------- "At a glance" grid ---------- */
        .glance {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 10px;
            margin-bottom: 6px;
        }

        .glance-item {
            background: var(--card-bg);
            border: 1px solid var(--border-color);
            border-radius: 18px;
            padding: 14px;
        }

        .glance-emoji {
            font-size: 24px;
        }

        .glance-title {
            margin-top: 6px;
            font-weight: 800;
            font-size: 14px;
            color: var(--text-main);
        }

        .glance-text {
            margin-top: 2px;
            font-size: 13px;
            line-height: 1.45;
            color: var(--text-muted);
        }

        /* ---------- Contact card ---------- */
        .contact {
            text-align: center;
            padding: 24px 18px;
        }

        .contact-emoji {
            font-size: 34px;
        }

        .contact-title {
            margin-top: 6px;
            font-size: 18px;
            font-weight: 900;
            color: var(--text-main);
        }

        .btn {
            display: inline-block;
            margin-top: 14px;
            padding: 12px 22px;
            border-radius: 14px;
            border: 2px solid var(--primary-color);
            font-size: 15px;
            font-weight: 800;
        }

        /* ---------- Footer ---------- */
        .foot {
            margin: 28px 0 8px;
            text-align: center;
            color: var(--text-muted);
            font-size: 12px;
        }

        @media (max-width: 380px) {
            .glance {
                grid-template-columns: 1fr;
            }

            .hero-title {
                font-size: 24px;
            }
        }
    </style>
    @stack('head')
</head>

<body>
    <main class="page">
        <header class="hero">
            <div class="hero-pill">@yield('eyebrow')</div>
            <div class="hero-title" role="heading" aria-level="1">@yield('heading')</div>
            <div class="hero-lead">@yield('lead')</div>
        </header>

        @yield('content')

        <div class="foot">
            © {{ date('Y') }} Kulmiss · {{ $appName }}<br>
            <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>
        </div>
    </main>

    @stack('scripts')
</body>

</html>