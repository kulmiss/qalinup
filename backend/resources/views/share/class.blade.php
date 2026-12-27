@extends('share.layout')

@section('style')
    .code { font-size: 32px; font-weight: 800; letter-spacing: 6px; text-align: center; padding: 22px 8px; margin-top: 14px; }
@endsection

@section('content')
    <h1>{{ $title }}</h1>
    <div class="meta">{{ __('Class code') }}</div>
    <div class="card code">{{ $code }}</div>
@endsection
