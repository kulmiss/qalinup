@extends('site.card')

@section('title', __('emails.unsubscribed.title'))

@section('content')
    <h1>✓ {{ __('emails.unsubscribed.title') }}</h1>
    <p>{{ __('emails.unsubscribed.body', ['app' => $appName]) }}</p>
@endsection
