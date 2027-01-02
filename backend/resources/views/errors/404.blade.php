@extends('site.card')

@section('title', 'Page not found')

@section('head')
    <meta name="robots" content="noindex">
@endsection

@section('content')
    <h1>This page isn't here</h1>
    <p>The link may be old, or the person who shared it made it private.</p>
    <a class="btn main" href="/">Go to the front page</a>
    @include('landing.store')
@endsection
