{{-- A page with one short message in the middle: /open, unsubscribed, 404. --}}
@extends('site.layout')

@section('frame-style')
    .note-page { background: var(--soft); min-height: calc(100vh - 68px); padding: clamp(40px, 10vh, 110px) 18px; }
    .note-card { max-width: 520px; margin: 0 auto; background: var(--card); border: 1px solid var(--line); border-radius: 32px; padding: clamp(28px, 6vw, 48px); text-align: center; }
    .note-card h1 { font-size: 2.125rem; }
    .note-card p { color: var(--sub); font-size: 1.125rem; margin: 14px 0 0; }
    .note-card .btn { width: 100%; margin-top: 12px; }
    .note-card p + .btn { margin-top: 28px; }
    .note-card .main { background: #4255ff; color: #fff; }
    .note-card .main:hover { background: #2f42ec; }
@endsection

@section('main')
    <main class="note-page">
        <div class="note-card">
            @yield('content')
        </div>
    </main>
@endsection
