{{--
    The frame of every page on the website: head, header, footer.

    Sections: title (or full-title), description, head (extra tags), nav,
    frame-style and style (extra CSS), main, footnote, scripts.
    Inside the app (Settings → Help, Terms, ...) the header, footer and
    buttons are hidden, and the app's own colours are used.
--}}
@php
    $so = app()->getLocale() === 'so';
    $t = fn (string $en, string $somali) => $so ? $somali : $en;
    $store = config('app.play_store_url');
@endphp
<!DOCTYPE html>
<html lang="{{ $so ? 'so' : 'en' }}">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{!! trim($__env->yieldContent('full-title')) ?: trim($__env->yieldContent('title')) . ' – ' . e($appName) !!}</title>
    <meta name="description" content="@yield('description')">
    <meta name="theme-color" content="#4255FF">
    @yield('head')
    <script>
        // Light or dark, as picked at the bottom of the page (or as the phone is set).
        (function () {
            var saved = null;
            try { saved = localStorage.getItem('theme'); } catch (e) {}
            document.documentElement.dataset.theme =
                (saved ? saved === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches) ? 'dark' : 'light';
        })();
    </script>
    <style>
        @include('site.style')
        @yield('frame-style')
        @yield('style')
    </style>
</head>

<body>
    <script>
        // Opened inside the app? It adds its own colours to the page (--accent-glow
        // is only ever set there). Links keep that with ?app=1.
        if (getComputedStyle(document.documentElement).getPropertyValue('--accent-glow').trim() || /[?&]app=1/.test(location.search)) {
            document.documentElement.classList.add('in-app');
        }
    </script>

    <header class="top">
        <div class="wrap nav">
            <a href="/" class="logo"><svg viewBox="0 0 100 100" aria-hidden="true"><path fill="currentColor" fill-rule="evenodd" d="M50 2a48 46 0 1 0 28 83l9 11 11-9-10-11A48 46 0 0 0 50 2Zm0 21c14 0 25 11 25 25 0 4-1 8-3 11L62 47 47 59l12 14c-3 1-6 1-9 1-14 0-25-12-25-26s11-25 25-25Z"/></svg>{{ $appName }}</a>
            <nav aria-label="{{ $t('Main', 'Ugu weyn') }}">
                @yield('nav')
            </nav>
            <a class="btn small" href="{{ $store }}">{{ $t('Get the app', 'Hel app-ka') }}</a>
        </div>
    </header>

    @yield('main')

    <footer class="foot">
        <div class="wrap">
            <ul>
                <li><a href="/about">{{ $t('About', 'Nagu saabsan') }}</a></li>
                <li><a href="/faq">{{ $t('Help', 'Caawimaad') }}</a></li>
                <li><a href="/privacy">{{ $t('Privacy', 'Asturnaanta') }}</a></li>
                <li><a href="/terms">{{ $t('Terms', 'Shuruudaha') }}</a></li>
                <li><a href="mailto:info@kulmiss.com">info@kulmiss.com</a></li>
            </ul>
            <button class="theme" id="themeToggle" type="button">
                <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18Zm0 2.2v13.6a6.8 6.8 0 0 1 0-13.6Z"/></svg>
                <span class="to-dark">{{ $t('Dark theme', 'Muuqaal madow') }}</span><span class="to-light">{{ $t('Light theme', 'Muuqaal iftiin leh') }}</span>
            </button>
            <small>© {{ date('Y') }} <a href="https://kulmiss.com">Kulmiss</a> · {{ $appName }}@yield('footnote')</small>
        </div>
    </footer>

    <script>
        (function () {
            var root = document.documentElement;
            // Screenshots follow the page's theme, not only the phone's.
            function pictures() {
                document.querySelectorAll('source[data-dark]').forEach(function (s) {
                    s.media = root.dataset.theme === 'dark' ? 'all' : 'not all';
                });
            }
            var system = matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
            if (root.dataset.theme !== system) pictures();
            document.getElementById('themeToggle').addEventListener('click', function () {
                root.dataset.theme = root.dataset.theme === 'dark' ? 'light' : 'dark';
                try { localStorage.setItem('theme', root.dataset.theme); } catch (e) {}
                pictures();
            });
            if (root.classList.contains('in-app')) {
                document.querySelectorAll('a[href^="/"]').forEach(function (a) { a.href += (a.search ? '&' : '?') + 'app=1'; });
            }
        })();
    </script>
    @yield('scripts')
</body>

</html>
