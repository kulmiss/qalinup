@extends('site.layout')

@php
    use App\Models\Config;
    use App\Models\FlashcardProgress;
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
        ['flashcards', 'Flashcards', 'Flip it. Swipe right if you knew it.', 'A flashcard: 3 cards known, 1 still learning'],
        ['test', 'Test', 'Real questions from your own cards.', 'A test question made from your own cards'],
        ['match', 'Match', 'Pair them all against the clock.', 'The Match game: pair each term with its meaning'],
        ['speed', 'Speed Round', 'Quick answers build combos.', 'Speed Round: 80 points, a combo, and 52 seconds left'],
        ['truefalse', 'True or False', 'Is it the right meaning? Decide fast.', 'True or False: a term, a meaning and two buttons'],
        ['memory', 'Memory', 'Turn two cards over, find the pairs.', 'The Memory game with three pairs found'],
    ];

    // The cards to try on the first screen: [front, back].
    $tryCards = [
        ['Mitochondria', 'Makes energy for the cell'],
        ['Osmosis', 'Water moving through a membrane'],
        ['Qalin', 'The Somali word for pen'],
        ['H₂O', 'Water'],
        ['7 × 8', '56'],
    ];

    // Days a card waits when you know it every time: the real schedule.
    $waits = [];
    for ($row = new FlashcardProgress(), $at = now(), $i = 0; $i < 5; $i++) {
        ReviewScheduler::apply($row, true, $at);
        $waits[] = $row->interval_days;
        $at = $row->due_at->copy();
    }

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
.band { padding: clamp(64px, 9vw, 128px) 0; }
.blue { background: var(--brand); color: #fff; }
.sun { background: var(--sun); color: #15143a; }
h2 { font-size: clamp(2.25rem, 5vw, 4rem); line-height: 1.04; letter-spacing: -.03em; }
.lead { font-size: 1.25rem; max-width: 48ch; margin-top: 18px; color: var(--sub); text-wrap: pretty; }
.blue .lead { color: var(--on-brand); }
.sun .lead { color: #40381a; }
.note { color: var(--sub); font-size: .9375rem; margin-top: 14px; }
.actions { margin-top: 30px; }
.sun .btn { background: #15143a; color: #fff; }
.sun .btn:hover { background: #2a2968; }

/* First screen: cards to try */
.hero { background: var(--brand); color: #fff; overflow: hidden; }
.hero .wrap { display: grid; grid-template-columns: minmax(0, .85fr) minmax(0, 1fr); gap: clamp(32px, 6vw, 90px); align-items: center; min-height: min(800px, calc(100vh - 80px)); padding-block: 48px 64px; }
.hero h1 { font-size: clamp(2.75rem, 6vw, 5.25rem); line-height: 1.02; letter-spacing: -.035em; }
.hero p { font-size: 1.3125rem; line-height: 1.45; color: var(--on-brand); max-width: 34ch; margin: 22px 0 30px; text-wrap: pretty; }
.facts { display: flex; flex-wrap: wrap; gap: 6px 22px; list-style: none; margin-top: 24px; font-weight: 700; }
.facts li::before { content: "✓"; color: var(--sun); font-weight: 900; margin-right: 8px; }
.try { position: relative; height: 560px; touch-action: pan-y; user-select: none; -webkit-user-select: none; }
.sheet { position: absolute; inset: 0 0 100px; border-radius: 44px; background: var(--sun); transform: rotate(7deg) translate(10px, 14px); }
.sheet.green { background: #1fc58a; transform: rotate(-6deg) translate(-10px, 10px); }
.try .card { position: absolute; inset: 0 0 100px; width: 100%; border: 0; background: none; font: inherit; color: var(--ink); cursor: pointer; transform-style: preserve-3d; transform: perspective(1600px); transition: transform .4s cubic-bezier(.3, .9, .3, 1); }
.try .card.back { transform: perspective(1600px) rotateY(180deg); }
.try .card.right { transform: perspective(1600px) translateX(130%) rotate(24deg); }
.try .card.left { transform: perspective(1600px) translateX(-130%) rotate(-24deg); }
.try .card.new { transition: none; transform: perspective(1600px) scale(.94); }
.face { position: absolute; inset: 0; display: grid; place-items: center; padding: 64px 28px; border-radius: 44px; background: var(--paper); backface-visibility: hidden; -webkit-backface-visibility: hidden; text-align: center; font-weight: 800; letter-spacing: -.03em; line-height: 1.1; font-size: clamp(2rem, 4.4vw, 3.75rem); box-shadow: 0 40px 70px -36px #0a092dcc; }
.face + .face { transform: rotateY(180deg); font-size: clamp(1.625rem, 3vw, 2.5rem); }
.face small { position: absolute; left: 0; right: 0; font-size: 1.0625rem; font-weight: 700; letter-spacing: 0; color: var(--sub); }
.face small:first-child { top: 28px; }
.face small:last-child { bottom: 28px; }
.knew { position: absolute; inset: auto 0 0; display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
.knew .btn { background: #fff; color: #15143a; padding-inline: 12px; }
.knew .btn:hover { background: #eef0ff; }
.knew .btn:first-child { background: #ffffff29; color: #fff; }
.knew .btn:first-child:hover { background: #ffffff42; }
.done { position: absolute; inset: 0; z-index: 1; display: none; align-content: center; justify-items: start; padding: clamp(28px, 5vw, 56px); border-radius: 44px; background: var(--paper); color: var(--ink); }
.done h2 { font-size: clamp(2rem, 4vw, 3.25rem); }
.done p { color: var(--sub); font-size: 1.1875rem; margin: 14px 0 24px; }
.done button { margin-top: 14px; min-height: 44px; border: 0; background: none; color: inherit; font: inherit; font-weight: 800; text-decoration: underline; text-underline-offset: 5px; cursor: pointer; }
.over .done { display: grid; }
.over .card, .over .knew { visibility: hidden; }

/* When a card comes back */
.path { display: grid; grid-template-columns: 1fr 1.5fr 2.2fr 3fr 4fr; align-items: end; margin-top: 64px; border-bottom: 5px solid var(--ink); list-style: none; }
.path li { position: relative; padding-bottom: 30px; text-align: end; }
.path li::after { content: ""; position: absolute; right: 26px; bottom: -14px; width: 22px; height: 22px; border-radius: 50%; background: #4255ff; border: 5px solid var(--bg); }
.path b { display: inline-grid; place-content: center; text-align: center; width: clamp(64px, 8.6vw, 112px); aspect-ratio: 3 / 4; border-radius: 18px; background: #4255ff; color: #fff; font-size: clamp(1.75rem, 4vw, 3.25rem); font-weight: 900; line-height: 1; letter-spacing: -.04em; transform: rotate(3deg); }
.path li:nth-child(even) b { background: var(--sun); color: #15143a; transform: rotate(-3deg); }
.path small { font-size: 1rem; font-weight: 800; letter-spacing: 0; }

/* Charts */
.chart { background: var(--card); border: 1px solid var(--line); border-radius: 40px; padding: clamp(20px, 3vw, 34px); }
.chart h3 + p { color: var(--sub); margin-top: 6px; }
.review { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 24px; margin-top: 72px; }
.chart { display: flex; flex-direction: column; }
.goals button { font: inherit; font-weight: 800; min-height: 48px; padding: 8px 18px; border-radius: 14px; border: 2px solid var(--line); background: none; color: var(--ink); cursor: pointer; }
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

/* Week */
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

/* Phones */
.phone { padding: 8px; border-radius: 40px; background: #0d0c2b; box-shadow: inset 0 0 0 1.5px #ffffff30, 0 40px 60px -28px #0a092d99; }
.phone img { width: 100%; border-radius: 32px; background: var(--soft); }

/* Study modes: a row to swipe */
.deck { display: flex; gap: 22px; overflow-x: auto; scroll-snap-type: x mandatory; scroll-padding-inline: max(clamp(18px, 4vw, 40px), (100vw - 1120px) / 2); padding: 12px max(clamp(18px, 4vw, 40px), (100vw - 1120px) / 2) 28px; margin-top: 44px; scrollbar-width: none; }
.deck::-webkit-scrollbar { display: none; }
.deck article { flex: 0 0 min(360px, 82vw); height: 600px; border-radius: 44px; padding: 34px 30px 0; overflow: hidden; scroll-snap-align: start; background: var(--c); color: #15143a; }
.deck h3, .trio h3 { font-size: 2.125rem; line-height: 1.1; letter-spacing: -.02em; }
.deck p { margin: 8px 0 26px; font-weight: 600; font-size: 1.125rem; }
.deck .phone { width: 88%; margin: 0 auto; }
.deck-top { display: flex; align-items: end; justify-content: space-between; gap: 24px; }
.arrows { display: flex; gap: 10px; }
.arrows button { width: 56px; height: 56px; border: 0; border-radius: 18px; background: #ffffff29; color: #fff; cursor: pointer; }
.arrows button:hover { background: #ffffff42; }
.arrows svg { width: 26px; height: 26px; display: block; margin: auto; }

/* Leaderboard and badges */
.win { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: clamp(32px, 6vw, 90px); align-items: center; }
.pair { display: flex; align-items: flex-start; gap: 20px; }
.pair .phone { flex: 1; max-width: 270px; }
.pair .phone + .phone { margin-top: 70px; }

/* Notes, class, Somali */
.trio { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 20px; margin-top: 52px; }
.trio article { border-radius: 40px; padding: 32px 30px 0; height: 540px; overflow: hidden; background: var(--c); color: var(--on); }
.trio p { margin: 10px 0 28px; font-size: 1.125rem; }
.trio .phone { width: min(260px, 90%); margin-inline: auto; }

/* Plus */
.plus { display: grid; grid-template-columns: minmax(0, .8fr) minmax(0, 1fr); gap: clamp(32px, 6vw, 90px); align-items: center; }
.wa { background: #0b6b46; color: #fff; margin-top: 30px; }
.wa:hover { background: #085538; }
.wa svg { width: 26px; height: 26px; }
.plans { background: var(--paper); color: var(--ink); border-radius: 44px; padding: clamp(16px, 3vw, 40px); }
table { width: 100%; border-collapse: collapse; }
th, td { padding: 14px 12px; text-align: left; border-top: 1.5px solid var(--line); }
thead th { border: 0; font-size: 1.1875rem; font-weight: 800; }
tbody th { font-weight: 600; }
td:last-child { font-weight: 800; }

/* Questions */
.ask { display: grid; grid-template-columns: minmax(0, .8fr) minmax(0, 1fr); gap: 32px clamp(32px, 6vw, 90px); }
details { border-top: 1.5px solid var(--line); }
details:last-child { border-bottom: 1.5px solid var(--line); }
summary { display: flex; justify-content: space-between; gap: 16px; align-items: center; padding: 20px 0; font-weight: 800; font-size: 1.3125rem; cursor: pointer; list-style: none; }
summary::-webkit-details-marker { display: none; }
summary::after { content: "+"; font-size: 1.75rem; line-height: 1; color: var(--blue); }
details[open] summary::after { content: "–"; }
details p { color: var(--sub); padding-bottom: 22px; max-width: 60ch; }

/* Last words, and the button that stays on phones */
.last { overflow: hidden; padding-bottom: 0; }
.last .wrap > div:first-child { padding-bottom: clamp(64px, 9vw, 128px); }
.last .pair { align-self: end; height: 440px; }
.last .actions { display: flex; flex-wrap: wrap; gap: 10px 14px; align-items: center; }
.plain { font-weight: 800; padding: 14px 10px; text-decoration: underline; text-underline-offset: 6px; text-decoration-thickness: 2px; }
.scan { margin-top: 36px; display: flex; align-items: center; gap: 18px; font-weight: 700; line-height: 1.35; }
.qr { width: 124px; height: 124px; border-radius: 18px; flex: none; background: #fff; }
.stay { position: fixed; inset: auto 0 0; z-index: 9; padding: 10px 14px calc(10px + env(safe-area-inset-bottom, 0px)); background: var(--bg); border-top: 1px solid var(--line); transform: translateY(110%); visibility: hidden; transition: transform .25s, visibility .25s; }
.stay.on { transform: none; visibility: visible; }
.stay .btn { width: 100%; }
@media (min-width: 761px) { .stay { display: none; } }

@media (max-width: 960px) {
    .hero .wrap { min-height: 0; padding-block: 20px 44px; gap: 28px; }
    .hero .wrap, .review, .win, .plus, .ask { grid-template-columns: minmax(0, 1fr); }
    .hero p { font-size: 1.1875rem; margin: 14px 0 20px; }
    .try { height: 470px; margin-inline: 10px; }
    .trio { grid-template-columns: minmax(0, 1fr); }
    .trio article { height: 470px; }
    .pair { justify-content: center; }
}
@media (max-width: 760px) {
    .path { grid-template-columns: repeat(5, 1fr); }
    .path li { text-align: center; padding-bottom: 26px; }
    .path li::after { right: calc(50% - 11px); }
    .path b { width: 92%; border-radius: 14px; }
    .path small { font-size: .8125rem; }
    .chart { border-radius: 30px; }
    .deck article { height: 560px; }
    .arrows, .last .scan { display: none; }
    .pair { gap: 12px; }
    .pair .phone { padding: 5px; border-radius: 26px; }
    .pair .phone img { border-radius: 21px; }
    .hero .btn, .actions .btn, .wa, .done .btn { width: 100%; }
    .last .wrap > div:first-child { padding-bottom: 0; }
    .last .pair { height: 330px; }
    .plans { border-radius: 32px; }
    th, td { padding: 12px 8px; font-size: 1rem; }
}
@endsection

@section('main')
    <main>
        <section class="hero">
            <div class="wrap">
                <div>
                    <h1>Go on, try a card</h1>
                    <p>This is how {{ $appName }} helps you study for exams. Tap the card, say if you knew it, and it comes back right before you forget.</p>
                    @include('landing.store')
                    <ul class="facts">
                        <li>Free to start</li>
                        <li>English and Somali</li>
                        <li>For Android</li>
                    </ul>
                </div>
                <div class="try" id="try">
                    <div class="sheet green"></div>
                    <div class="sheet"></div>
                    <button class="card" id="card" type="button">
                        <span class="face" id="front"><small id="count">Card 1 of {{ count($tryCards) }}</small><span id="term">{{ $tryCards[0][0] }}</span><small>Tap to turn it over</small></span>
                        <span class="face" id="back" aria-hidden="true"><span id="meaning">{{ $tryCards[0][1] }}</span></span>
                    </button>
                    <div class="knew">
                        <button class="btn" id="miss" type="button">Still learning</button>
                        <button class="btn" id="know" type="button">I knew it</button>
                    </div>
                    <div class="done" id="done" tabindex="-1">
                        <h2 id="score"></h2>
                        <p id="next"></p>
                        @include('landing.store')
                        <button id="again" type="button">Play again</button>
                    </div>
                </div>
            </div>
        </section>

        <section class="band" id="review">
            <div class="wrap">
                <h2>Knew it? See you later, card.</h2>
                <p class="lead">Every time you know a card, it waits longer. Miss it, and it comes back the same day. You only study what you are about to forget.</p>
                <ol class="path" aria-label="Known every time, a card waits {{ implode(', ', array_slice($waits, 0, -1)) }} and then {{ end($waits) }} days.">
                    @foreach ($waits as $days)
                        <li><b>{{ $days }}<small>{{ $days === 1 ? 'day' : 'days' }}</small></b></li>
                    @endforeach
                </ol>

                <div class="review">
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
                    <div class="chart">
                        <h3 id="weekTitle">20 cards a day: goal reached on 5 of 7 days</h3>
                        <p>Pick a daily goal. Miss one day, and a streak freeze keeps your streak. An example week:</p>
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
            </div>
        </section>

        <section class="band blue" id="features">
            <div class="wrap deck-top">
                <h2>One set of cards, six ways to play</h2>
                <div class="arrows">
                    <button type="button" id="prev" aria-label="Previous"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></button>
                    <button type="button" id="more" aria-label="Next"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M9 5l7 7-7 7"/></svg></button>
                </div>
            </div>
            <div class="deck" id="deck" tabindex="0" role="group" aria-label="Study modes">
                @foreach ($modes as $i => [$shot, $name, $text, $alt])
                    <article style="--c:{{ ['#fff', '#ffcd1f', '#9ff0cd', '#ffb196', '#bfe3ff', '#d9ccff'][$i] }}">
                        <h3>{{ $name }}</h3>
                        <p>{{ $text }}</p>
                        @include('landing.phone', ['shot' => $shot, 'sizes' => '248px', 'alt' => $alt])
                    </article>
                @endforeach
            </div>
        </section>

        <section class="band sun">
            <div class="wrap win">
                <div>
                    <h2>Beat your friends. Keep the badge.</h2>
                    <p class="lead">Match and Speed Round have a leaderboard for every set. Send a friend a challenge and see who is faster.</p>
                    <div class="actions">@include('landing.store')</div>
                </div>
                <div class="pair">
                    @include('landing.phone', ['shot' => 'leaderboard', 'sizes' => '(max-width: 760px) 44vw, 254px', 'alt' => 'A leaderboard: first place of 4 players'])
                    @include('landing.phone', ['shot' => 'achievements', 'sizes' => '(max-width: 760px) 44vw, 254px', 'alt' => 'Achievements: 4 of 6 badges earned'])
                </div>
            </div>
        </section>

        <section class="band" id="community">
            <div class="wrap">
                <h2>Made for how you really study</h2>
                <div class="trio">
                    <article style="--c:#ffcd1f;--on:#15143a">
                        <h3>Notes into cards</h3>
                        <p>Take a photo of a page or choose a PDF. AI suggests the cards, you check them.</p>
                        @include('landing.phone', ['shot' => 'ai', 'sizes' => '244px', 'alt' => 'Cards suggested from notes, ready to check and edit'])
                    </article>
                    <article style="--c:#9ff0cd;--on:#0c3324">
                        <h3>One code, one class</h3>
                        <p>Teachers share sets with the class and see who studied.</p>
                        @include('landing.phone', ['shot' => 'class', 'sizes' => '244px', 'alt' => 'A class in the app: the class code, two sets, and how much each student has mastered'])
                    </article>
                    <article style="--c:#4255ff;--on:#fff">
                        <h3>Af-Soomaali, too</h3>
                        <p>Change the language in Settings, and the app speaks Somali.</p>
                        @include('landing.phone', ['shot' => 'home-so', 'sizes' => '244px', 'alt' => 'The home screen in Somali'])
                    </article>
                </div>
            </div>
        </section>

        <section class="band blue" id="plus">
            <div class="wrap plus">
                <div>
                    <h2>Free to start. Plus for no limits.</h2>
                    <p class="lead">Pay with EVC Plus, ZAAD or SAHAL. Plus does not renew by itself, and if you renew early the new days are added to what you have left.</p>
                    @if ($whatsAppUrl)
                        <a class="btn wa" href="{{ $whatsAppUrl }}">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="M3.5 20.5l1.3-4.4a8.7 8.7 0 1 1 3.3 3.2z"/><path d="M9 8.3c-.6 2.9 3.3 6.9 6.3 6.4l.7-1.6-2-1.2-1 .9c-.8-.4-1.5-1.1-1.9-1.9l.9-1-1.1-2z"/></svg>
                            Become a Plus member on WhatsApp
                        </a>
                    @endif
                </div>
                <div class="plans">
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

        <section class="band sun last" id="last">
            <div class="wrap win">
                <div>
                    <h2>Your next exam starts with one card</h2>
                    <div class="actions">
                        @include('landing.store')
                        <a class="plain" href="mailto:info@kulmiss.com">Ask us a question</a>
                    </div>
                    <div class="scan">{!! QrCode::svg($storeUrl, 'QR code for Google Play') !!}<span>On a computer?<br>Scan this with<br>your phone.</span></div>
                </div>
                <div class="pair">
                    @include('landing.phone', ['shot' => 'home', 'sizes' => '(max-width: 760px) 44vw, 254px', 'alt' => 'The home screen: 12 cards to review, 14 of 20 cards done today, and a 6-day streak'])
                    @include('landing.phone', ['shot' => 'set', 'sizes' => '(max-width: 760px) 44vw, 254px', 'alt' => 'A flashcard set in the app with its list of study modes'])
                </div>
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

    // ---- First screen: cards to try ----
    const cards = {{ Js::from($tryCards) }};
    const card = $('card');
    let at, known, busy = false, dragFrom = null, swiped = false;

    const show = () => {
        swiped = false;
        $('count').textContent = `Card ${at + 1} of ${cards.length}`;
        [$('term').textContent, $('meaning').textContent] = cards[at];
        turn(false);
    };
    const turn = (back) => {
        card.className = back ? 'card back' : 'card';
        $('front').setAttribute('aria-hidden', back);
        $('back').setAttribute('aria-hidden', !back);
    };
    const start = () => {
        at = known = 0;
        $('try').classList.remove('over');
        show();
    };
    const finish = () => {
        const missed = cards.length - known;
        $('try').classList.add('over');
        $('score').textContent = `You knew ${known} of ${cards.length}`;
        $('next').textContent = (missed === 0 ? 'They all come back tomorrow, and then 3 days later.'
            : missed === 1 ? 'The one you missed comes back today, until you know it.'
            : `The ${missed} you missed come back today, until you know them.`) + ' Now do it with your own subjects.';
        $('done').focus({ preventScroll: true });
    };
    const answer = (knew) => {
        if (busy) return;
        busy = true;
        known += knew;
        card.className = `card ${knew ? 'right' : 'left'}`;
        setTimeout(() => {
            busy = false;
            if (++at === cards.length) return finish();
            card.className = 'card new';
            card.offsetWidth; // starts small, without an animation
            show();
        }, 280);
    };
    card.addEventListener('click', () => {
        if (!swiped && !busy) turn(!card.classList.contains('back'));
    });
    card.addEventListener('pointerdown', (e) => { dragFrom = e.clientX; swiped = false; });
    addEventListener('pointerup', (e) => {
        if (dragFrom === null) return;
        const moved = e.clientX - dragFrom;
        dragFrom = null;
        if (Math.abs(moved) > 50) { swiped = true; answer(moved > 0); }
    });
    addEventListener('pointercancel', () => { dragFrom = null; });
    $('know').addEventListener('click', () => answer(true));
    $('miss').addEventListener('click', () => answer(false));
    $('again').addEventListener('click', start);
    start();

    // ---- 30 days: every day against smart review ----
    const waits = {{ Js::from($waits) }};
    const CARDS = 20, DAYS = 30;
    const reviewDays = [1];
    for (let i = 0, day = 1; i < waits.length; i++) {
        day += waits[i];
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

    // ---- Study modes: arrows ----
    const step = (way) => $('deck').scrollBy({ left: way * ($('deck').firstElementChild.offsetWidth + 22), behavior: 'smooth' });
    $('prev').addEventListener('click', () => step(-1));
    $('more').addEventListener('click', () => step(1));

    // ---- Phones: the button stays in reach between the first and last one ----
    const out = new Set();
    const watch = new IntersectionObserver((entries) => {
        for (const e of entries) e.isIntersecting ? out.delete(e.target) : out.add(e.target);
        $('stay').classList.toggle('on', out.size === 2);
    });
    watch.observe(document.querySelector('.hero'));
    watch.observe($('last'));
}
</script>
@endsection
