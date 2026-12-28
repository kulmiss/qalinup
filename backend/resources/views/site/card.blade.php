{{-- A page with one short message in the middle: /open, unsubscribed, 404. --}}
@extends('site.layout')

@section('frame-style')
    .note-page { background: var(--brand); overflow: hidden; min-height: calc(100vh - 80px); padding: clamp(40px, 10vh, 110px) 18px; }
    .note-stack { position: relative; max-width: 520px; margin: 0 auto; }
    .note-stack::before, .note-stack::after { content: ""; position: absolute; inset: 0; border-radius: 44px; background: #1fc58a; transform: rotate(-5deg) translate(-8px, 8px); }
    .note-stack::after { background: var(--sun); transform: rotate(6deg) translate(8px, 12px); }
    .note-card { position: relative; z-index: 1; margin: 0 auto; background: var(--paper); border-radius: 44px; padding: clamp(28px, 6vw, 48px); text-align: center; }
    .note-card h1 { font-size: 2.125rem; }
    .note-card p { color: var(--sub); font-size: 1.125rem; margin: 14px 0 0; }
    .note-card .btn { width: 100%; margin-top: 12px; }
    .note-card p + .btn { margin-top: 28px; }
    .note-card .main { background: #4255ff; color: #fff; }
    .note-card .main:hover { background: #2f42ec; }
@endsection

@section('main')
    <main class="note-page">
        <div class="note-stack">
            <div class="note-card">
                @yield('content')
            </div>
        </div>
    </main>
@endsection
