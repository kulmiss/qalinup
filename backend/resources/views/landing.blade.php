@extends('site.layout')

@php
    use App\Models\Config;
    use App\Services\ReviewScheduler;
    use App\Support\QrCode;

    // (rescue: the page still opens when the database is down.)
    $setting = fn (string $key, int $default) => rescue(fn () => Config::getInt($key, $default), $default, false);
    $storeUrl = config('app.play_store_url');

    // The same number the app shows: Nova → Settings → support → whatsapp.
    $support = rescue(fn () => Config::getJson('support'), [], false);
    $whatsApp = is_scalar($support['whatsapp'] ?? null) ? trim((string) $support['whatsapp']) : '';
    $whatsAppDigits = preg_replace('/\D/', '', $whatsApp);
    $whatsAppUrl = strlen($whatsAppDigits) >= 8
        ? "https://wa.me/{$whatsAppDigits}?" . http_build_query(['text' => "Hi! I want to become a {$appName} Plus member."], '', '&', PHP_QUERY_RFC3986)
        : null;

    $modes = [
        ['flashcards', 'Flashcards', 'Flip a card, then swipe: you know it, or you are still learning it.', 'A flashcard: 3 cards known, 1 still learning'],
        ['test', 'Test', 'Real questions from your own cards, with a result at the end.', 'A test question made from your own cards'],
        ['match', 'Match', 'Pair every term with its meaning against the clock.', 'The Match game: pair each term with its meaning'],
        ['speed', 'Speed Round', 'Answer as many as you can. Quick answers build combos.', 'Speed Round: 80 points, a combo, and 52 seconds left'],
        ['truefalse', 'True or False', 'Does this meaning belong to this term?', 'True or False: a term, a meaning and two buttons'],
        ['memory', 'Memory', 'Turn two cards over and find the pairs.', 'The Memory game with three pairs found'],
    ];

    // Example week: cards studied each day (null = missed, freeze used).
    $week = ['Mon' => 24, 'Tue' => 20, 'Wed' => 32, 'Thu' => null, 'Fri' => 21, 'Sat' => 28, 'Sun' => 14];

    $free = $setting('ai_cards_free_per_month', 3);
    $compare = [
        ['Make and share flashcard sets', 'Yes', 'Yes'],
        ['Flashcards mode', 'Unlimited', 'Unlimited'],
        ['Tests and games', 'Once per set', 'Unlimited'],
        ['Cards from a photo or PDF', $free . ' a month', $setting('ai_cards_plus_per_month', 50) . ' a month'],
        ['Streak freezes', '1 a week', '2 a week'],
        ['Pictures on your cards', 'No', 'Yes'],
        ['Ads', 'Yes', 'None'],
    ];

    $questions = [
        ['Is it really free?', "Yes. You can make sets, share them, review with flashcards and try every game without paying. Plus is only for people who want more."],
        ['Which phones does it work on?', 'Android phones, from Google Play. There is no iPhone version yet.'],
        ['How do I sign in?', 'With your Google account. There is no new password to remember.'],
        ['Do I have to type every card?', "No. You can study sets that other students shared, or take a photo of your notes and let AI suggest the cards ({$free} times a month for free)."],
        ['How do I pay for Plus?', 'With mobile money: EVC Plus, ZAAD or SAHAL. It does not renew by itself, so you never pay by surprise.'],
    ];
@endphp

@section('full-title', $appName . ' – Study smarter')
@section('description', 'Make flashcards, play study games and review each card right before you forget it. Free on Google Play, in English and Somali.')

@section('head')
    <link rel="canonical" href="{{ url('/') }}">
    {{-- Rich previews when the website link is shared --}}
    <meta property="og:type" content="website">
    <meta property="og:site_name" content="{{ $appName }}">
    <meta property="og:title" content="{{ $appName }} – Study smarter">
    <meta property="og:description" content="Make flashcards, play study games and review each card right before you forget it.">
    <meta property="og:url" content="{{ url('/') }}">
    <meta property="og:image" content="{{ \App\Support\ShareCards::appUrl() }}">
    <meta property="og:image:width" content="1200">
    <meta property="og:image:height" content="630">
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:image" content="{{ \App\Support\ShareCards::appUrl() }}">
@endsection

@section('nav')
    <a href="#review">How it works</a>
    <a href="#features">Study modes</a>
    <a href="#community">Classes</a>
    <a href="#plus">Plus</a>
@endsection

@section('style')
.band { padding: clamp(60px, 8vw, 112px) 0; }
.soft { background: var(--soft); }
h2 { font-size: clamp(2rem, 4.4vw, 3.25rem); }
.lead { color: var(--sub); font-size: 1.1875rem; max-width: 56ch; margin-top: 16px; text-wrap: pretty; }
.note { color: var(--sub); font-size: .9375rem; margin-top: 14px; }
.plain { font-weight: 800; padding: 14px 10px; text-decoration: underline; text-underline-offset: 6px; text-decoration-thickness: 2px; }
.actions { display: flex; flex-wrap: wrap; gap: 10px 14px; align-items: center; }

/* Phones */
.phone { width: 280px; padding: 9px; border-radius: 42px; background: #15143a; box-shadow: inset 0 0 0 1.5px #ffffff2e, 0 30px 60px -18px #0a092d80; }
.phone img { width: 100%; border-radius: 33px; background: var(--soft); }

/* Hero */
.hero { background: var(--brand); color: #fff; overflow: hidden; }
.hero .wrap { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.12fr); gap: 32px; align-items: center; min-height: min(760px, calc(100vh - 68px)); }
.hero h1 { font-size: clamp(2.75rem, 6.4vw, 5rem); line-height: 1; letter-spacing: -.035em; }
.hero p { font-size: 1.25rem; max-width: 36ch; margin: 22px 0 28px; text-wrap: pretty; }
.facts { display: flex; flex-wrap: wrap; gap: 6px 22px; list-style: none; margin-top: 22px; font-weight: 700; }
.facts li::before { content: "✓"; color: var(--sun); font-weight: 900; margin-right: 8px; }
.scan { display: flex; align-items: center; gap: 16px; margin-top: 30px; font-weight: 700; line-height: 1.35; }
.qr { width: 108px; height: 108px; border-radius: 14px; flex: none; background: #fff; }
.stage { position: relative; height: 700px; }
.stage > * { position: absolute; left: 50%; }
.stage .mid { top: 50px; width: 272px; margin-left: -136px; z-index: 3; }
.stage .left { top: 150px; margin-left: -322px; width: 236px; transform: rotate(-7deg); z-index: 2; }
.stage .right { top: 150px; margin-left: 88px; width: 236px; transform: rotate(7deg); z-index: 2; }
.paper { width: 250px; height: 330px; border-radius: 30px; z-index: 1; }
.paper.a { background: var(--sun); top: 26px; margin-left: -262px; transform: rotate(-19deg); }
.paper.b { background: #18ae79; top: 14px; margin-left: 28px; transform: rotate(16deg); }
.paper.c { background: #ff8a5c; top: 420px; margin-left: 96px; transform: rotate(28deg); }

/* Three steps */
.steps { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 24px; margin-top: 44px; list-style: none; }
.steps li { background: var(--soft); border-radius: 32px; padding: 30px 28px 0; overflow: hidden; display: flex; flex-direction: column; }
.steps p { color: var(--sub); margin: 8px 0 28px; }
.steps .phone { width: min(236px, 100%); margin: auto auto -190px; }

/* Charts */
.chart { background: var(--card); border: 1px solid var(--line); border-radius: 28px; padding: clamp(20px, 3vw, 34px); }
.chart h3 + p { color: var(--sub); margin-top: 6px; }
.review { display: grid; grid-template-columns: minmax(0, 1.25fr) minmax(0, 1fr); gap: 24px; margin-top: 48px; }
.chart { display: flex; flex-direction: column; }
.bars { display: flex; align-items: flex-end; gap: clamp(6px, 1.4vw, 16px); height: 280px; margin-top: 24px; border-bottom: 2px solid var(--line); }
.bar { flex: 1; max-width: 112px; height: 100%; display: flex; flex-direction: column; justify-content: flex-end; text-align: center; }
.bar b { font-size: 1.125rem; font-variant-numeric: tabular-nums; line-height: 1.5; }
.bar i { display: block; height: calc((100% - 28px) * var(--h)); min-height: 5px; background: var(--blue); border-radius: 8px 8px 0 0; transition: height .35s cubic-bezier(.2, .8, .2, 1); }
.bar.missed i { background: var(--orange); }
.bar.missed b { color: var(--orange); font-size: 1rem; }
.axis { color: var(--sub); font-size: .9375rem; margin-top: 8px; }
.say { font-weight: 800; font-size: 1.1875rem; margin-top: 18px; min-height: 3.1em; }
.answers { display: flex; flex-wrap: wrap; gap: 10px; margin-top: auto; }
.answers button, .goals button { font: inherit; font-weight: 800; min-height: 48px; padding: 8px 18px; border-radius: 14px; border: 2px solid var(--line); background: none; color: var(--ink); cursor: pointer; }
.answers button:hover, .goals button:hover { border-color: var(--blue); }
.answers .know { background: #4255ff; border-color: #4255ff; color: #fff; }
.answers .know:hover { background: #2f42ec; }

.lines { position: relative; margin-top: 20px; flex: 1; min-height: 300px; }
.lines svg { position: absolute; inset: 0; width: 100%; height: 100%; overflow: visible; }
.lines text { fill: var(--sub); font: 600 14px Urbanist, system-ui, sans-serif; }
.lines text.end { fill: var(--ink); font-weight: 800; font-size: 16px; }
.tip { position: absolute; top: 0; pointer-events: none; background: var(--ink); color: var(--bg); border-radius: 12px; padding: 8px 12px; font-size: .9375rem; line-height: 1.4; white-space: nowrap; opacity: 0; }
.key { display: flex; flex-wrap: wrap; gap: 6px 20px; font-size: .9375rem; font-weight: 700; margin-top: 14px; }
.key span::before { content: ""; display: inline-block; width: 18px; height: 4px; border-radius: 2px; background: var(--c); margin-right: 8px; vertical-align: middle; }

/* Study modes: pick one, see it on the phone */
.modes { display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: clamp(32px, 8vw, 120px); align-items: center; }
.picks { display: grid; gap: 8px; margin-top: 32px; }
.picks button { display: grid; grid-template-columns: 9rem minmax(0, 1fr); gap: 2px 20px; align-items: baseline; width: 100%; padding: 15px 20px; border: 2px solid transparent; border-radius: 18px; background: none; color: inherit; font: inherit; text-align: start; cursor: pointer; }
.picks b { font-size: 1.25rem; font-weight: 800; letter-spacing: -.01em; }
.picks span { color: var(--sub); }
.picks button:hover { border-color: var(--line); }
.picks button[aria-pressed="true"] { background: var(--card); border-color: var(--blue); }
.show { display: grid; }
.show .phone { grid-area: 1 / 1; width: 300px; }
.show .phone:not(.on) { display: none; }

/* Week */
.week { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.25fr); gap: clamp(32px, 6vw, 88px); align-items: center; }
.goals { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 18px; }
.goals button { min-width: 58px; }
.goals button[aria-pressed="true"] { background: var(--ink); border-color: var(--ink); color: var(--bg); }
.days { position: relative; display: grid; grid-template-columns: repeat(7, minmax(0, 1fr)); gap: clamp(6px, 1.4vw, 14px); height: 270px; margin-top: 26px; border-bottom: 2px solid var(--line); }
.day { display: flex; flex-direction: column; justify-content: flex-end; align-items: center; height: 100%; font-weight: 800; font-variant-numeric: tabular-nums; }
.day i { width: 100%; max-width: 64px; height: calc(var(--n) / 60 * 100%); background: var(--blue-pale); border-radius: 8px 8px 0 0; transition: background .2s; }
.day.hit i { background: var(--blue); }
.day svg { width: 34px; height: 34px; color: var(--ice); margin-bottom: 10px; }
.goal-line { position: absolute; left: 0; right: 0; bottom: calc(var(--goal) / 60 * 100%); border-top: 2px dashed var(--ink); transition: bottom .3s; }
/* In the empty Thursday column, so it never covers a bar. */
.goal-line span { position: absolute; left: 50%; transform: translateX(-50%); bottom: 3px; white-space: nowrap; font-size: clamp(.8125rem, 1.6vw, .9375rem); font-weight: 800; background: var(--card); padding: 0 4px; line-height: 1.3; }
.day span { position: relative; z-index: 1; background: var(--card); padding: 0 4px; line-height: 1.3; margin-bottom: 2px; }
.names { display: grid; grid-template-columns: repeat(7, minmax(0, 1fr)); text-align: center; color: var(--sub); font-size: .9375rem; font-weight: 700; margin-top: 8px; }

/* Win something */
.win { display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: clamp(32px, 6vw, 88px); align-items: center; }
.pair { display: flex; align-items: flex-start; gap: 22px; }
.pair .phone { width: 262px; }
.pair .phone + .phone { margin-top: 64px; }

/* Panels with a phone */
.duo { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 24px; }
.panel { border-radius: 36px; padding: clamp(28px, 4vw, 52px) clamp(22px, 4vw, 52px) 0; overflow: hidden; display: flex; flex-direction: column; }
.panel h2 { font-size: clamp(1.75rem, 3.2vw, 2.5rem); }
.panel p { margin: 14px 0 36px; font-size: 1.125rem; max-width: 42ch; }
.panel .phone { margin: auto auto -150px; width: min(290px, 100%); }
.night { background: #1c1b52; color: #fff; }
.green { background: #b8f0d6; color: #0c3324; }
.coral { grid-column: 1 / -1; background: #ffb899; color: #43190a; display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: 0 48px; align-items: center; }
.coral .phone { margin: 0 clamp(0px, 6vw, 90px) -260px 0; }
.coral div { padding-bottom: clamp(28px, 4vw, 52px); }

/* Plus */
.plus { background: var(--sun); color: #1b1f3b; }
.plus .wrap { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.3fr); gap: clamp(32px, 6vw, 88px); align-items: center; }
.plus .lead { color: #40381a; }
.wa { background: #0b6b46; color: #fff; margin-top: 26px; }
.wa:hover { background: #085538; }
.wa svg { width: 26px; height: 26px; }
.plus .note { color: #40381a; font-weight: 600; }
table { width: 100%; border-collapse: collapse; background: #fff; border-radius: 28px; overflow: hidden; }
th, td { padding: 14px 16px; text-align: left; border-top: 1px solid #ececf4; }
thead th { border: 0; font-size: 1.125rem; font-weight: 800; padding-top: 22px; }
tbody th { font-weight: 600; }
th:first-child { padding-left: clamp(16px, 2.4vw, 28px); }
td:nth-child(2) { color: #555b7a; }
th:last-child, td:last-child { font-weight: 800; background: #eef0ff; }

/* Questions */
.ask { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.6fr); gap: 32px clamp(32px, 6vw, 88px); }
details { border-top: 1px solid var(--line); }
details:last-child { border-bottom: 1px solid var(--line); }
summary { display: flex; justify-content: space-between; gap: 16px; align-items: center; padding: 18px 0; font-weight: 800; font-size: 1.25rem; cursor: pointer; list-style: none; }
summary::-webkit-details-marker { display: none; }
summary::after { content: "+"; font-size: 1.75rem; line-height: 1; color: var(--blue); }
details[open] summary::after { content: "–"; }
details p { color: var(--sub); padding-bottom: 20px; max-width: 60ch; }

/* Last words, and the button that stays on phones */
.last { background: var(--brand); color: #fff; }
.last .wrap { display: flex; gap: 32px 64px; align-items: center; justify-content: space-between; }
.last .actions { margin-top: 28px; }
.last .scan { margin: 0; }
.last .qr { width: 150px; height: 150px; }
.stay { position: fixed; inset: auto 0 0; z-index: 9; padding: 10px 14px calc(10px + env(safe-area-inset-bottom, 0px)); background: var(--bg); border-top: 1px solid var(--line); transform: translateY(110%); visibility: hidden; transition: transform .25s, visibility .25s; }
.stay.on { transform: none; visibility: visible; }
.stay .btn { width: 100%; }
@media (min-width: 761px) { .stay { display: none; } }

@media (max-width: 1020px) {
    .hero .wrap { grid-template-columns: minmax(0, 1fr); min-height: 0; padding-top: 40px; text-align: center; gap: 0; }
    .hero p { margin-inline: auto; }
    .hero .actions, .facts { justify-content: center; }
    .hero .scan { display: none; }
    .stage { height: 560px; }
    .review, .modes, .week, .win, .ask, .plus .wrap { grid-template-columns: minmax(0, 1fr); }
    .pair, .show { justify-content: center; }
}
@media (max-width: 760px) {
    .duo, .coral { grid-template-columns: minmax(0, 1fr); }
    .steps { grid-template-columns: minmax(0, 1fr); }
    .coral .phone { margin: 0 auto -260px; }
    .stage { height: 440px; }
    .stage .mid { width: 220px; margin-left: -110px; top: 44px; }
    .stage .left { width: 180px; margin-left: -205px; }
    .stage .right { width: 180px; margin-left: 25px; }
    .paper { width: 170px; height: 230px; }
    .paper.a { margin-left: -180px; }
    .paper.b { margin-left: 10px; }
    .paper.c, .last .scan { display: none; }
    .picks button { grid-template-columns: minmax(0, 1fr); padding: 12px 16px; }
    .picks button:not([aria-pressed="true"]) span { display: none; }
    .show .phone { width: 250px; }
    .pair { gap: 12px; }
    .pair .phone { width: 50%; padding: 6px; border-radius: 28px; }
    .pair .phone img { border-radius: 22px; }
    .pair .phone + .phone { margin-top: 36px; }
    th, td { padding: 12px 10px; font-size: 1rem; }
}
@endsection

@section('main')
    <main>
        <section class="hero">
            <div class="wrap">
                <div>
                    <h1>What will you learn today?</h1>
                    <p>Make flashcards, play with them, and see each one again right before you forget it. Walk into your exam ready.</p>
                    <div class="actions">
                        @include('landing.store')
                        <a class="plain" href="#review">See how it works</a>
                    </div>
                    <ul class="facts">
                        <li>Free to start</li>
                        <li>English and Somali</li>
                        <li>For Android</li>
                    </ul>
                    <div class="scan">{!! QrCode::svg($storeUrl, 'QR code for Google Play') !!}<span>On a computer?<br>Scan this with your phone.</span></div>
                </div>
                <div class="stage" id="stage">
                    {{-- Phones: a smaller "sizes" than drawn, so the 400 px picture is used (still 2× sharp) and shows sooner. --}}
                    <div class="paper a"></div>
                    <div class="paper b"></div>
                    <div class="paper c"></div>
                    @include('landing.phone', ['shot' => 'flashcards', 'class' => 'left', 'sizes' => '(max-width: 760px) 110px, 218px', 'alt' => $modes[0][3]])
                    @include('landing.phone', ['shot' => 'match', 'class' => 'right', 'sizes' => '(max-width: 760px) 110px, 218px', 'alt' => $modes[2][3]])
                    @include('landing.phone', ['shot' => 'home', 'class' => 'mid', 'sizes' => '(max-width: 760px) 130px, 254px', 'now' => true, 'alt' => 'The home screen: 12 cards to review, 14 of 20 cards done today, and a 6-day streak'])
                </div>
            </div>
        </section>

        <section class="band">
            <div class="wrap">
                <h2>Studying in three steps</h2>
                <ol class="steps">
                    <li>
                        <h3>Make a set, or find one</h3>
                        <p>Type your cards, take a photo of your notes, or open a set another student shared.</p>
                        @include('landing.phone', ['shot' => 'set', 'sizes' => '218px', 'alt' => 'A flashcard set in the app with its list of study modes'])
                    </li>
                    <li>
                        <h3>Play with it</h3>
                        <p>Swipe cards, take a test, or race the clock. Every right answer counts as progress.</p>
                        @include('landing.phone', ['shot' => 'test', 'sizes' => '218px', 'alt' => $modes[1][3]])
                    </li>
                    <li>
                        <h3>Come back when it's time</h3>
                        <p>The home screen shows which cards need a review today. A few minutes is enough.</p>
                        @include('landing.phone', ['shot' => 'home', 'sizes' => '218px', 'alt' => 'The home screen with 12 cards to review'])
                    </li>
                </ol>
            </div>
        </section>

        <section class="band soft" id="review">
            <div class="wrap">
                <h2>Cards come back right before you forget them</h2>
                <p class="lead">Know a card, and {{ $appName }} waits longer before it asks again. Miss it, and it comes back the same day. The app keeps the plan for every card, so you only open Review.</p>

                <div class="review">
                    <div class="chart">
                        <h3>Try it: answer one card</h3>
                        <p>Each bar is one answer. Its height is how many days the card then stays away.</p>
                        <div class="bars" id="bars" role="img" aria-label="Known five times in a row, a card waits 1, 3, 8, 20 and then 50 days."></div>
                        <p class="axis">Your answers, in order</p>
                        <p class="say" id="say" aria-live="polite"></p>
                        <div class="answers">
                            <button type="button" class="know" id="know">I knew it</button>
                            <button type="button" id="miss">I missed it</button>
                            <button type="button" id="again">Start over</button>
                        </div>
                    </div>

                    <div class="chart">
                        <h3>4 rounds in the first month, not 30</h3>
                        <p>Answers needed to keep a 20-card set fresh for 30 days.</p>
                        <div class="lines" id="lines" role="img" aria-label="After 30 days: 600 answers when you repeat the set every day, 80 answers with smart review.">
                            <svg aria-hidden="true"></svg>
                            <div class="tip"></div>
                        </div>
                        <div class="key"><span style="--c:var(--orange)">Repeat every day</span><span style="--c:var(--blue)">Smart review</span></div>
                        <p class="note">Counted from the app's own schedule (days 1, 2, 5 and 13) when you know every card. Cards you miss come back more often.</p>
                    </div>
                </div>
            </div>
        </section>

        <section class="band" id="features">
            <div class="wrap modes">
                <div>
                    <h2>One set, six ways to study</h2>
                    <p class="lead">Type your cards once. Every set works in every mode. Tap one to see it:</p>
                    <div class="picks" id="picks">
                        @foreach ($modes as $i => [$shot, $name, $text])
                            <button type="button" aria-pressed="{{ $i === 2 ? 'true' : 'false' }}" data-shot="{{ $shot }}"><b>{{ $name }}</b><span>{{ $text }}</span></button>
                        @endforeach
                    </div>
                </div>
                <div class="show" id="show">
                    @foreach ($modes as $i => [$shot, $name, $text, $alt])
                        @include('landing.phone', ['shot' => $shot, 'class' => "show-{$shot}" . ($i === 2 ? ' on' : ''), 'sizes' => '282px', 'alt' => $alt])
                    @endforeach
                </div>
            </div>
        </section>

        <section class="band soft">
            <div class="wrap week">
                <div>
                    <h2>A small goal every day, and room for one bad one</h2>
                    <p class="lead">Pick 10, 20, 30 or 50 cards a day. Study on any day and your streak grows. Miss one day in the week, and a streak freeze keeps the streak alive.</p>
                </div>
                <div class="chart">
                    <h3 id="weekTitle">20 cards a day: goal reached on 5 of 7 days</h3>
                    <p>An example week. Choose another goal:</p>
                    <div class="goals" id="goals" role="group" aria-label="Cards a day">
                        @foreach ([10, 20, 30, 50] as $goal)
                            <button type="button" data-goal="{{ $goal }}" aria-pressed="{{ $goal === 20 ? 'true' : 'false' }}">{{ $goal }}</button>
                        @endforeach
                    </div>
                    <div class="days" id="days" style="--goal:20">
                        @foreach ($week as $day => $cards)
                            <div class="day {{ $cards >= 20 ? 'hit' : '' }}" data-cards="{{ $cards ?? 0 }}" role="img" aria-label="{{ $day }}: {{ $cards === null ? 'missed, streak freeze used' : $cards . ' cards' }}">
                                @if ($cards === null)
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2v20M3.3 7l17.4 10M20.7 7 3.3 17M9.5 3.5 12 6l2.5-2.5M9.5 20.5 12 18l2.5 2.5M3 10.5 6.5 9.5 5.5 6M21 13.5l-3.5 1 1 3.5M3 13.5l3.5 1-1 3.5M21 10.5l-3.5-1 1-3.5"/></svg>
                                @else
                                    <span>{{ $cards }}</span><i style="--n:{{ $cards }}"></i>
                                @endif
                            </div>
                        @endforeach
                        <div class="goal-line"><span id="goalLabel">Goal 20</span></div>
                    </div>
                    <div class="names" aria-hidden="true">
                        @foreach (array_keys($week) as $day)
                            <span>{{ $day }}</span>
                        @endforeach
                    </div>
                    <p class="note">Thursday was missed. The freeze was used by itself, and the streak still reads 6 days on Sunday.</p>
                </div>
            </div>
        </section>

        <section class="band">
            <div class="wrap win">
                <div>
                    <h2>Beat your friends, collect the badges</h2>
                    <p class="lead">Match and Speed Round have a leaderboard for every set. Send a friend a challenge and see who is faster. Badges show how far you have come.</p>
                    <div class="actions" style="margin-top:28px">@include('landing.store')</div>
                </div>
                <div class="pair">
                    @include('landing.phone', ['shot' => 'leaderboard', 'sizes' => '(max-width: 760px) 45vw, 244px', 'alt' => 'A leaderboard: first place of 4 players'])
                    @include('landing.phone', ['shot' => 'achievements', 'sizes' => '(max-width: 760px) 45vw, 244px', 'alt' => 'Achievements: 4 of 6 badges earned'])
                </div>
            </div>
        </section>

        <section class="band" id="community" style="padding-top:0">
            <div class="wrap duo">
                <div class="panel night">
                    <h2>Your notes become cards</h2>
                    <p>Take a photo of a page or choose a PDF. AI suggests the cards, you check and fix them, then save the set.</p>
                    @include('landing.phone', ['shot' => 'ai', 'sizes' => '272px', 'alt' => 'Cards suggested from notes, ready to check and edit'])
                </div>
                <div class="panel green">
                    <h2>A class with one code</h2>
                    <p>Teachers make a class, share the code and add sets. Then they see who studied, and how much each student knows.</p>
                    @include('landing.phone', ['shot' => 'class', 'sizes' => '272px', 'alt' => 'A class in the app: the class code, two sets, and how much each student has mastered'])
                </div>
                <div class="panel coral">
                    <div>
                        <h2>Prefer Somali? The app speaks it.</h2>
                        <p>Change the language in Settings and every screen follows: buttons, reminders and help.</p>
                    </div>
                    @include('landing.phone', ['shot' => 'home-so', 'sizes' => '272px', 'alt' => 'The home screen in Somali'])
                </div>
            </div>
        </section>

        <section class="band plus" id="plus">
            <div class="wrap">
                <div>
                    <h2>Start free. Go further with Plus.</h2>
                    <p class="lead">Pay with EVC Plus, ZAAD or SAHAL. Plus does not renew by itself, and if you renew early the new days are added to what you have left.</p>
                    @if ($whatsAppUrl)
                        <a class="btn wa" href="{{ $whatsAppUrl }}">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="M3.5 20.5l1.3-4.400a8.7 8.7 0 1 1 3.3 3.2z"/><path d="M9 8.300c-.6 2.9 3.3 6.9 6.3 6.4l.7-1.6-2-1.2-1 .9c-.8-.4-1.5-1.1-1.9-1.9l.9-1-1.1-2z"/></svg>
                            Become a Plus member on WhatsApp
                        </a>
                        <p class="note">WhatsApp: {{ $whatsApp }}</p>
                    @endif
                </div>
                <table>
                    <thead>
                        <tr><th scope="col">What you get</th><th scope="col">Free</th><th scope="col">Plus</th></tr>
                    </thead>
                    <tbody>
                        @foreach ($compare as [$what, $freePlan, $plusPlan])
                            <tr><th scope="row">{{ $what }}</th><td>{{ $freePlan }}</td><td>{{ $plusPlan }}</td></tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </section>

        <section class="band">
            <div class="wrap ask">
                <h2>Good questions</h2>
                <div>
                    @foreach ($questions as [$question, $answer])
                        <details @if ($loop->first) open @endif><summary>{{ $question }}</summary><p>{{ $answer }}</p></details>
                    @endforeach
                </div>
            </div>
        </section>

        <section class="band last" id="last">
            <div class="wrap">
                <div>
                    <h2>Your next exam starts with one card</h2>
                    <div class="actions">
                        @include('landing.store')
                        <a class="plain" href="mailto:info@kulmiss.com">Ask us a question</a>
                    </div>
                </div>
                <div class="scan">{!! QrCode::svg($storeUrl, 'QR code for Google Play') !!}<span>Scan with your phone<br>to install {{ $appName }}.</span></div>
            </div>
        </section>
    </main>
    <div class="stay" id="stay">@include('landing.store')</div>
@endsection

@section('footnote', ' · Names in the pictures are examples.')

@section('scripts')
<script>
{
    const $ = (id) => document.getElementById(id);

    // ---- One card: the same rules as ReviewScheduler on the server ----
    const rules = {{ Js::from([
        'ease' => ReviewScheduler::START_EASE,
        'minEase' => ReviewScheduler::MIN_EASE,
        'penalty' => ReviewScheduler::EASE_PENALTY,
        'max' => ReviewScheduler::MAX_INTERVAL_DAYS,
    ]) }};
    const plural = (n) => n + (n === 1 ? ' day' : ' days');
    let card, answers;

    const answer = (known) => {
        if (known) {
            const next = card.reps === 0 ? 1 : card.reps === 1 ? 3 : Math.ceil(+(card.days * card.ease).toFixed(4));
            card.days = Math.min(next, rules.max);
            card.reps++;
        } else {
            card = { reps: 0, days: 0, ease: Math.max(rules.minEase, +(card.ease - rules.penalty).toFixed(2)) };
        }
        answers.push({ known, days: card.days });
    };

    const drawBars = () => {
        const shown = answers.slice(-8);
        const top = Math.max(10, ...shown.map((a) => a.days));
        $('bars').innerHTML = shown.map((a) =>
            `<div class="bar${a.known ? '' : ' missed'}"><b>${a.known ? a.days : 'Missed'}</b><i style="--h:${a.days / top}"></i></div>`
        ).join('');
        const last = answers[answers.length - 1];
        $('bars').setAttribute('aria-label', 'Days the card stayed away after each answer: ' +
            (shown.map((a) => a.known ? a.days : 'missed').join(', ') || 'no answers yet'));
        $('say').textContent = !last ? 'A new card. Do you know it?'
            : !last.known ? 'Missed. It comes back today and starts again from 1 day.'
            : `You knew it. See it again in ${plural(last.days)}.`;
    };

    const startOver = (known) => {
        card = { reps: 0, days: 0, ease: rules.ease };
        answers = [];
        for (let i = 0; i < known; i++) answer(true);
        drawBars();
    };
    $('know').addEventListener('click', () => { answer(true); drawBars(); });
    $('miss').addEventListener('click', () => { answer(false); drawBars(); });
    $('again').addEventListener('click', () => startOver(0));
    startOver(5);

    // ---- 30 days: every day against smart review ----
    const CARDS = 20, DAYS = 30;
    const reviewDays = [1];
    for (let i = 0, day = 1; i < answers.length; i++) {
        day += answers[i].days;
        if (day <= DAYS) reviewDays.push(day);
    }
    const daily = (day) => day * CARDS;
    const smart = (day) => reviewDays.filter((d) => d <= day).length * CARDS;
    const box = $('lines'), svg = box.querySelector('svg'), tip = box.querySelector('.tip');
    const pad = { l: 38, r: 12, t: 26, b: 28 };
    let x, y;

    const drawLines = () => {
        const w = box.clientWidth, h = box.clientHeight;
        x = (day) => pad.l + (day - 1) / (DAYS - 1) * (w - pad.l - pad.r);
        y = (n) => h - pad.b - n / 600 * (h - pad.t - pad.b);
        const line = (fn) => {
            let d = `M${x(1)} ${y(fn(1))}`;
            for (let day = 2; day <= DAYS; day++) d += `H${x(day)}V${y(fn(day))}`;
            return d;
        };
        const draw = (fn, color) => {
            const d = line(fn);
            return `<path d="${d}V${y(0)}H${x(1)}Z" fill="${color}" opacity=".12"/>` +
                `<path d="${d}" fill="none" stroke="${color}" stroke-width="3" stroke-linejoin="round"/>` +
                `<circle cx="${x(DAYS)}" cy="${y(fn(DAYS))}" r="5.5" fill="${color}" stroke="var(--card)" stroke-width="2"/>`;
        };
        svg.innerHTML = [0, 200, 400, 600].map((n) =>
            `<line x1="${pad.l}" x2="${w - pad.r}" y1="${y(n)}" y2="${y(n)}" stroke="var(--line)"/>` +
            `<text x="${pad.l - 8}" y="${y(n) + 5}" text-anchor="end">${n}</text>`).join('') +
            [1, 10, 20, 30].map((d) => `<text x="${x(d)}" y="${h - 6}" text-anchor="${d === 1 ? 'start' : d === 30 ? 'end' : 'middle'}">Day ${d}</text>`).join('') +
            draw(daily, 'var(--orange)') + draw(smart, 'var(--blue)') +
            `<text class="end" x="${x(DAYS) - 12}" y="${y(600) - 9}" text-anchor="end">600 answers</text>` +
            `<text class="end" x="${x(DAYS)}" y="${y(80) - 13}" text-anchor="end">80 answers</text>` +
            `<line class="cross" y1="${pad.t}" y2="${h - pad.b}" stroke="var(--ink)" stroke-width="1.5" opacity="0"/>`;
    };
    const point = (e) => {
        const at = e.clientX - box.getBoundingClientRect().left;
        const day = Math.max(1, Math.min(DAYS, Math.round(1 + (at - x(1)) / (x(DAYS) - x(1)) * (DAYS - 1))));
        const cross = svg.querySelector('.cross');
        cross.setAttribute('x1', x(day));
        cross.setAttribute('x2', x(day));
        cross.setAttribute('opacity', '.5');
        tip.innerHTML = `<b>Day ${day}</b><br>Every day: ${daily(day)}<br>Smart review: ${smart(day)}`;
        const left = x(day) + 14;
        tip.style.left = (left + tip.offsetWidth > box.clientWidth ? x(day) - 14 - tip.offsetWidth : left) + 'px';
        tip.style.top = pad.t + 14 + 'px';
        tip.style.opacity = 1;
    };
    box.addEventListener('pointermove', point);
    box.addEventListener('pointerdown', point);
    box.addEventListener('pointerleave', () => {
        tip.style.opacity = 0;
        svg.querySelector('.cross').setAttribute('opacity', '0');
    });
    const resized = new ResizeObserver(drawLines);
    resized.observe(box);

    // ---- The example week ----
    const days = [...document.querySelectorAll('#days .day')];
    $('goals').addEventListener('click', (e) => {
        const button = e.target.closest('button');
        if (!button) return;
        const goal = +button.dataset.goal;
        for (const b of $('goals').children) b.setAttribute('aria-pressed', b === button);
        for (const d of days) d.classList.toggle('hit', +d.dataset.cards >= goal);
        const hits = days.filter((d) => +d.dataset.cards >= goal).length;
        $('days').style.setProperty('--goal', goal);
        $('goalLabel').textContent = `Goal ${goal}`;
        $('weekTitle').textContent = `${goal} cards a day: goal reached on ${hits} of 7 days`;
    });

    // ---- Study modes ----
    $('picks').addEventListener('click', (e) => {
        const button = e.target.closest('button');
        if (!button) return;
        for (const b of $('picks').children) b.setAttribute('aria-pressed', b === button);
        for (const p of $('show').children) p.classList.toggle('on', p.classList.contains(`show-${button.dataset.shot}`));
    });

    // ---- Phones: the button stays in reach between the first and last one ----
    const out = new Set();
    const watch = new IntersectionObserver((entries) => {
        for (const e of entries) e.isIntersecting ? out.delete(e.target) : out.add(e.target);
        $('stay').classList.toggle('on', out.size === 2);
    });
    watch.observe(document.querySelector('.hero .btn'));
    watch.observe($('last'));
}
</script>
@endsection
