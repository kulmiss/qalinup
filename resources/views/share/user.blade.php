@extends('share.layout')

@section('style')
    .stats { display: flex; gap: 10px; margin-top: 14px; }
    .stat { flex: 1; text-align: center; padding: 14px 8px; }
    .num { font-size: 24px; font-weight: 800; }
@endsection

@section('content')
    <h1>{{ $user->name }}</h1>
    <div class="meta">{{ $brand }} profile</div>

    <div class="stats">
        <div class="card stat"><div class="num">{{ $setsCount }}</div><div class="muted">{{ $setsCount === 1 ? 'set' : 'sets' }}</div></div>
        <div class="card stat"><div class="num">{{ $postsCount }}</div><div class="muted">{{ $postsCount === 1 ? 'post' : 'posts' }}</div></div>
    </div>
@endsection
