<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $appName }} – Study smarter</title>
    <meta name="description" content="Flashcards, quizzes and study games for your exams. Free.">

    {{-- Rich previews when the website link is shared --}}
    <meta property="og:type" content="website">
    <meta property="og:site_name" content="{{ $appName }}">
    <meta property="og:title" content="{{ $appName }} – Study smarter">
    <meta property="og:description" content="Flashcards, quizzes and study games for your exams. Free.">
    <meta property="og:url" content="{{ url('/') }}">
    <meta property="og:image" content="{{ \App\Support\ShareCards::appUrl() }}">
    <meta property="og:image:width" content="1200">
    <meta property="og:image:height" content="630">
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:image" content="{{ \App\Support\ShareCards::appUrl() }}">
    <script>
        (function() {
            const saved = localStorage.getItem('theme');
            const dark = saved ? saved === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches;
            document.documentElement.dataset.theme = dark ? 'dark' : 'light';
        })();
    </script>
    <style>
        :root {
            --bg: #ffffff;
            --bg-soft: #f4f5fa;
            --text: #1a1d28;
            --muted: #5c6275;
            --border: #e3e5ee;
            --card: #ffffff;
            --primary: #4f5bff;
            --primary-hover: #3d48e0;
            --tint: #e9ebff;
        }

        [data-theme="dark"] {
            --bg: #0b0e1d;
            --bg-soft: #141831;
            --text: #f2f3f8;
            --muted: #a3a8c3;
            --border: #262b4a;
            --card: #1a1f3b;
            --primary: #6c76ff;
            --primary-hover: #8a92ff;
            --tint: #1d2350;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
            background: var(--bg);
            color: var(--text);
            line-height: 1.5;
            transition: background .2s, color .2s;
        }

        a {
            color: inherit;
            text-decoration: none;
        }

        .wrap {
            max-width: 1180px;
            margin: 0 auto;
            padding: 0 24px;
        }

        /* Header */
        header {
            position: sticky;
            top: 0;
            z-index: 10;
            background: var(--bg);
            border-bottom: 1px solid var(--border);
        }

        .nav {
            display: flex;
            align-items: center;
            gap: 20px;
            height: 64px;
        }

        .logo {
            font-weight: 800;
            font-size: 1.5rem;
            color: var(--primary);
            letter-spacing: -.5px;
        }

        .nav-links {
            display: flex;
            gap: 18px;
            font-weight: 600;
            font-size: .95rem;
            color: var(--muted);
        }

        .nav-links a:hover {
            color: var(--text);
        }

        .search {
            flex: 1;
            max-width: 420px;
            display: flex;
            align-items: center;
            gap: 8px;
            background: var(--bg-soft);
            border-radius: 10px;
            padding: 0 14px;
            height: 40px;
            color: var(--muted);
        }

        .search input {
            border: 0;
            outline: 0;
            background: transparent;
            color: var(--text);
            width: 100%;
            font-size: .95rem;
        }

        .nav-right {
            margin-left: auto;
            display: flex;
            gap: 10px;
            align-items: center;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            height: 40px;
            padding: 0 18px;
            border-radius: 10px;
            font-weight: 700;
            font-size: .95rem;
            border: 0;
            cursor: pointer;
            background: transparent;
            color: var(--text);
        }

        .btn-primary {
            background: var(--primary);
            color: #fff;
        }

        .btn-primary:hover {
            background: var(--primary-hover);
        }

        .btn-lg {
            height: 52px;
            padding: 0 28px;
            font-size: 1.05rem;
            border-radius: 12px;
        }

        .icon-btn {
            width: 40px;
            padding: 0;
            font-size: 1.1rem;
            border: 1px solid var(--border);
        }

        /* Hero */
        .hero {
            background: var(--bg-soft);
            padding: 72px 0 56px;
            text-align: center;
            overflow: hidden;
        }

        .hero h1 {
            font-size: clamp(2.2rem, 5vw, 3.4rem);
            line-height: 1.1;
            letter-spacing: -1px;
            margin-bottom: 16px;
        }

        .hero p {
            color: var(--muted);
            font-size: 1.15rem;
            max-width: 620px;
            margin: 0 auto 28px;
        }

        .hero .sub-link {
            display: block;
            margin-top: 14px;
            color: var(--primary);
            font-weight: 700;
        }

        .tiles {
            display: flex;
            gap: 18px;
            margin-top: 48px;
            padding: 0 24px 8px;
            overflow-x: auto;
            scroll-snap-type: x mandatory;
            justify-content: safe center;
        }

        .tile {
            flex: 0 0 210px;
            height: 250px;
            border-radius: 20px;
            padding: 20px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            scroll-snap-align: center;
            text-align: left;
            transition: transform .2s;
        }

        .tile:hover {
            transform: translateY(-6px);
        }

        .tile h3 {
            font-size: 1.15rem;
        }

        .tile .art {
            font-size: 4.5rem;
            align-self: center;
        }

        .t1 {
            background: #4f5bff;
            color: #fff;
        }

        .t2 {
            background: #c9f7d4;
            color: #12361d;
        }

        .t3 {
            background: #ffd66b;
            color: #3d2e00;
        }

        .t4 {
            background: #ff9f8f;
            color: #3f120b;
        }

        .t5 {
            background: #b9e6ff;
            color: #0a2c40;
        }

        /* Feature sections */
        .feature {
            padding: 96px 0;
        }

        .feature .wrap {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 64px;
            align-items: center;
        }

        .feature.reverse .visual {
            order: -1;
        }

        .eyebrow {
            font-size: .8rem;
            font-weight: 800;
            letter-spacing: 1.5px;
            color: var(--muted);
            margin-bottom: 12px;
        }

        .feature h2 {
            font-size: clamp(1.8rem, 3.5vw, 2.6rem);
            line-height: 1.15;
            letter-spacing: -.5px;
            margin-bottom: 16px;
        }

        .feature p {
            color: var(--muted);
            font-size: 1.1rem;
            margin-bottom: 28px;
        }

        .visual {
            background: var(--bg-soft);
            border-radius: 24px;
            min-height: 340px;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 32px;
        }

        .tinted {
            background: var(--tint);
        }

        .tinted .visual {
            background: var(--card);
        }

        /* Mock flashcard */
        .flashcard {
            width: 100%;
            max-width: 360px;
            background: var(--card);
            border: 1px solid var(--border);
            border-radius: 18px;
            padding: 36px 24px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(0, 0, 0, .08);
        }

        .flashcard .term {
            font-size: 1.5rem;
            font-weight: 800;
            margin-bottom: 10px;
        }

        .flashcard .hint {
            color: var(--muted);
            font-size: .9rem;
        }

        .pill-row {
            display: flex;
            gap: 8px;
            justify-content: center;
            margin-top: 22px;
        }

        .pill {
            padding: 6px 12px;
            border-radius: 999px;
            font-size: .8rem;
            font-weight: 700;
            background: var(--bg-soft);
        }

        /* Mock feed */
        .feed {
            width: 100%;
            max-width: 380px;
            display: grid;
            gap: 12px;
        }

        .post {
            background: var(--card);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 14px 16px;
            display: flex;
            gap: 12px;
            align-items: center;
        }

        .avatar {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            flex-shrink: 0;
        }

        .post b {
            display: block;
            font-size: .95rem;
        }

        .post span {
            color: var(--muted);
            font-size: .85rem;
        }

        /* Plus card */
        .plus-card {
            width: 100%;
            max-width: 340px;
            border-radius: 18px;
            padding: 28px;
            background: linear-gradient(135deg, #4f5bff, #9b5bff);
            color: #fff;
        }

        .plus-card h3 {
            font-size: 1.4rem;
            margin-bottom: 14px;
        }

        .plus-card li {
            list-style: none;
            margin: 8px 0;
        }

        /* Footer */
        footer {
            border-top: 1px solid var(--border);
            padding: 56px 0 32px;
        }

        .foot-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
            gap: 32px;
        }

        footer h5 {
            font-size: .85rem;
            color: var(--muted);
            margin-bottom: 14px;
        }

        footer li {
            list-style: none;
            margin: 8px 0;
            font-weight: 600;
            font-size: .95rem;
        }

        footer li a:hover {
            color: var(--primary);
        }

        .foot-bottom {
            margin-top: 40px;
            padding-top: 20px;
            border-top: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            color: var(--muted);
            font-size: .9rem;
            flex-wrap: wrap;
            gap: 10px;
        }

        @media (max-width: 860px) {

            .nav-links,
            .search {
                display: none;
            }

            .feature {
                padding: 64px 0;
            }

            .feature .wrap {
                grid-template-columns: 1fr;
                gap: 32px;
            }

            .feature.reverse .visual {
                order: 0;
            }
        }
    </style>
</head>

<body>

    <header>
        <div class="wrap nav">
            <a href="/" class="logo">{{ $appName }}</a>
            <nav class="nav-links">
                <a href="#features">Study tools</a>
                <a href="#community">Community</a>
                <a href="#plus">{{ $appName }} Plus</a>
            </nav>
            <div class="search">
                🔍 <input type="text" placeholder="Flashcard sets, subjects…" aria-label="Search">
            </div>
            <div class="nav-right">
                <button class="btn icon-btn" id="themeToggle" aria-label="Toggle theme">🌙</button>
                <a href="{{ url(config('nova.path', '/nova') . '/login') }}" class="btn btn-primary">Admin Login</a>
            </div>
        </div>
    </header>

    <main>
        <!-- Hero -->
        <section class="hero">
            <div class="wrap">
                <h1>What will you learn today?</h1>
                <p>Make flashcard sets, practise anywhere, and learn together with other students — all in one app.</p>
                <a href="#features" class="btn btn-primary btn-lg">Get the app</a>
                <a href="#plus" class="sub-link">Discover {{ $appName }} Plus</a>
            </div>
            <div class="tiles">
                <a href="#features" class="tile t1">
                    <h3 role="heading" aria-level="2">Flashcards</h3>
                    <div class="art">🗂️</div>
                </a>
                <a href="#features" class="tile t2">
                    <h3 role="heading" aria-level="2">Practice</h3>
                    <div class="art">✍️</div>
                </a>
                <a href="#community" class="tile t3">
                    <h3 role="heading" aria-level="2">Feed</h3>
                    <div class="art">📰</div>
                </a>
                <a href="#community" class="tile t4">
                    <h3 role="heading" aria-level="2">Share sets</h3>
                    <div class="art">🤝</div>
                </a>
                <a href="#plus" class="tile t5">
                    <h3 role="heading" aria-level="2">{{ $appName }} Plus</h3>
                    <div class="art">⭐</div>
                </a>
            </div>
        </section>

        <!-- Feature 1 -->
        <section class="feature" id="features">
            <div class="wrap">
                <div>
                    <div class="eyebrow">CREATE</div>
                    <h2>Your notes, turned into flashcards.</h2>
                    <p>Add a term and its meaning, and {{ $appName }} turns it into a set you can flip through, shuffle and review again and again.</p>
                    <a href="#" class="btn btn-primary btn-lg">Start a set</a>
                </div>
                <div class="visual">
                    <div class="flashcard">
                        <div class="term">Photosynthesis</div>
                        <div class="hint">Tap to flip</div>
                        <div class="pill-row">
                            <span class="pill">Biology</span><span class="pill">24 cards</span>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Feature 2 -->
        <section class="feature reverse" id="community">
            <div class="wrap">
                <div>
                    <div class="eyebrow">CONNECT</div>
                    <h2>Learn alongside other students.</h2>
                    <p>Follow what others are studying, discover new sets in your feed, and share your own with friends and classmates.</p>
                    <a href="#" class="btn btn-primary btn-lg">Explore the feed</a>
                </div>
                <div class="visual">
                    <div class="feed">
                        <div class="post">
                            <div class="avatar" style="background:#ffd66b"></div>
                            <div><b>Chemistry basics</b><span>40 cards · shared today</span></div>
                        </div>
                        <div class="post">
                            <div class="avatar" style="background:#c9f7d4"></div>
                            <div><b>English vocabulary</b><span>65 cards · 2h ago</span></div>
                        </div>
                        <div class="post">
                            <div class="avatar" style="background:#ff9f8f"></div>
                            <div><b>Geography capitals</b><span>30 cards · yesterday</span></div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Feature 3 (tinted) -->
        <section class="feature tinted" id="plus">
            <div class="wrap">
                <div>
                    <div class="eyebrow">GO FURTHER</div>
                    <h2>Unlock more with {{ $appName }} Plus.</h2>
                    <p>Get extra features that help you study faster and prepare with confidence for your exams.</p>
                    <a href="#" class="btn btn-primary btn-lg">Learn about Plus</a>
                </div>
                <div class="visual">
                    <div class="plus-card">
                        <h3>⭐ {{ $appName }} Plus</h3>
                        <ul>
                            <li>✔ Unlimited sets</li>
                            <li>✔ Ad-free studying</li>
                            <li>✔ Premium study tools</li>
                        </ul>
                    </div>
                </div>
            </div>
        </section>
    </main>

    <footer>
        <div class="wrap">
            <div class="foot-grid">
                <div>
                    <h5 role="heading" aria-level="2">About</h5>
                    <ul>
                        <li><a href="https://kulmiss.com">Kulmiss</a></li>
                        <li><a href="mailto:info@kulmiss.com">Contact</a></li>
                    </ul>
                </div>
                <div>
                    <h5 role="heading" aria-level="2">Study</h5>
                    <ul>
                        <li><a href="#features">Flashcards</a></li>
                        <li><a href="#community">Feed</a></li>
                        <li><a href="#plus">{{ $appName }} Plus</a></li>
                    </ul>
                </div>
                <div>
                    <h5 role="heading" aria-level="2">Legal</h5>
                    <ul>
                        <li><a href="#">Privacy</a></li>
                        <li><a href="#">Terms</a></li>
                    </ul>
                </div>
                <div>
                    <h5 role="heading" aria-level="2">Admin</h5>
                    <ul>
                        <li><a href="{{ url(config('nova.path', '/nova') . '/login') }}">Admin Login</a></li>
                    </ul>
                </div>
            </div>
            <div class="foot-bottom">
                <span>© {{ date('Y') }} Kulmiss · {{ $appName }}</span>
                <span>Made for students</span>
            </div>
        </div>
    </footer>

    <script>
        const btn = document.getElementById('themeToggle');
        const root = document.documentElement;
        const setIcon = () => btn.textContent = root.dataset.theme === 'dark' ? '☀️' : '🌙';
        setIcon();
        btn.addEventListener('click', () => {
            root.dataset.theme = root.dataset.theme === 'dark' ? 'light' : 'dark';
            localStorage.setItem('theme', root.dataset.theme);
            setIcon();
        });
    </script>

</body>

</html>