{{--
    Text pages: Help, About, Terms, Privacy, Delete account (and pages/so/*).
    Sections: title, heading, lead, content. The app opens these too, so the
    classes the app colours (subtitle, faq-content, footer-note) keep their names.
--}}
@extends('site.layout')

@section('description', trim($__env->yieldContent('title')) . ' – ' . $appName)

@section('nav')
    <a href="/#review">{{ app()->getLocale() === 'so' ? 'Sida uu u shaqeeyo' : 'How it works' }}</a>
    <a href="/#plus">Plus</a>
@endsection

@section('frame-style')
    .head { position: relative; overflow: hidden; background: var(--brand); color: #fff; padding: clamp(36px, 6vw, 72px) 0 clamp(76px, 9vw, 116px); }
    .head h1 { font-size: clamp(2.125rem, 5vw, 3.5rem); max-width: 18ch; }
    .head::before, .head::after { content: ""; position: absolute; right: max(4vw, (100vw - 1080px) / 2); top: 22%; width: 200px; height: 260px; border-radius: 34px; background: #1fc58a; transform: rotate(-12deg); }
    .head::after { background: var(--sun); transform: rotate(9deg) translate(26px, 8px); }
    @media (max-width: 1020px) { .head::before, .head::after { display: none; } }
    .subtitle { font-size: 1.1875rem; max-width: 58ch; margin-top: 14px; }
    .read { max-width: 860px; margin: -48px auto 0; padding: 0 clamp(18px, 4vw, 40px) clamp(48px, 7vw, 88px); }
    .box, details { background: var(--card); border: 1px solid var(--line); border-radius: 32px; padding: clamp(22px, 3vw, 34px); margin-bottom: 14px; position: relative; }
    .box h2 { font-size: 1.5rem; margin-bottom: 10px; }
    .box ul, .box ol { padding-left: 1.25em; }
    .box li { margin: 6px 0; }
    .box li::marker { color: var(--blue); font-weight: 800; }
    .read a { color: var(--blue); font-weight: 700; }
    details { padding: 0; }
    summary { padding: 18px clamp(20px, 3vw, 30px); font-weight: 800; font-size: 1.1875rem; cursor: pointer; display: flex; justify-content: space-between; gap: 16px; align-items: center; list-style: none; }
    summary::-webkit-details-marker { display: none; }
    summary::after { content: "+"; font-size: 1.75rem; line-height: 1; color: var(--blue); }
    details[open] summary::after { content: "–"; }
    .faq-content { padding: 0 clamp(20px, 3vw, 30px) 22px; }
    .footer-note { margin: 24px 4px 0; color: var(--sub); }
    .get { max-width: 860px; margin: 0 auto clamp(48px, 7vw, 88px); padding: 0 clamp(18px, 4vw, 40px); }
    .get div { background: var(--sun); color: #15143a; border-radius: 36px; padding: clamp(24px, 4vw, 40px); display: flex; flex-wrap: wrap; gap: 18px 32px; align-items: center; justify-content: space-between; }
    .get b { font-size: 1.5rem; font-weight: 800; line-height: 1.2; }
    .get .btn { background: #15143a; color: #fff; }
    .get .btn:hover { background: #2a2968; }
    .in-app .head::before, .in-app .head::after { display: none; }
    .in-app .head { background: none; color: inherit; padding: 4px 0 18px; }
    .in-app .head h1 { font-size: 1.625rem; }
    .in-app .head .subtitle { font-size: 1rem; }
    .in-app .head .wrap, .in-app .read { padding: 0; margin-top: 0; }
@endsection

@section('main')
    <main>
        <div class="head">
            <div class="wrap">
                <h1>@yield('heading')</h1>
                <p class="subtitle">@yield('lead')</p>
            </div>
        </div>
        <div class="read">
            @yield('content')
        </div>
    </main>
    <aside class="get">
        <div>
            <b>{{ __('emails.open.store', ['app' => $appName]) }}</b>
            @include('landing.store')
        </div>
    </aside>
@endsection
