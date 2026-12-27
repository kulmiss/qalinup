@extends('share.layout')

@section('style')
    .head { display: flex; align-items: center; gap: 10px; }
    .avatar {
        width: 42px; height: 42px; border-radius: 50%; object-fit: cover;
        background: var(--accent); color: #fff; font-weight: 800;
        display: flex; align-items: center; justify-content: center; flex-shrink: 0;
    }
    .name { font-weight: 800; }
    .body { margin-top: 12px; font-size: 16px; line-height: 1.5; white-space: pre-line; }
    .img { width: 100%; display: block; border-radius: 10px; margin-top: 12px; }
@endsection

@section('content')
    <div class="card">
        <div class="head">
            @if ($avatar)
                <img class="avatar" src="{{ $avatar }}" alt="">
            @else
                <div class="avatar">{{ mb_strtoupper(mb_substr($name, 0, 1)) }}</div>
            @endif
            <div>
                <div class="name" role="heading" aria-level="1">{{ $name }}</div>
                <div class="meta">{{ $post->created_at?->diffForHumans() }}</div>
            </div>
        </div>

        @if (trim((string) $post->body) !== '')
            <div class="body">{{ $post->body }}</div>
        @endif

        @foreach ($photos as $src)
            <img class="img" src="{{ $src }}" alt="" loading="lazy">
        @endforeach
    </div>
@endsection
