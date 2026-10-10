@extends('share.layout')

@section('style')
    .term { font-weight: 800; margin-bottom: 6px; }
    .def { color: var(--sub); line-height: 1.5; }
    .more { text-align: center; margin-top: 12px; font-size: 14px; }
@endsection

@section('content')
    <h1>{{ $set->title }}</h1>
    <div class="meta">{{ $count }} {{ $count === 1 ? 'card' : 'cards' }} · by {{ $name }}</div>

    @foreach ($preview as $c)
        <div class="card">
            <div class="term">{{ $c->term }}</div>
            <div class="def">{{ $c->definition }}</div>
        </div>
    @endforeach

    @if ($count > $preview->count())
        <div class="more muted">+ {{ $count - $preview->count() }} more in the app</div>
    @endif
@endsection
