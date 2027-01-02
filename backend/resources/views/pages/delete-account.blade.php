@extends('pages.layout')

@section('title')
Delete your account
@endsection
@section('heading')
Delete your {{ $appName }} account
@endsection
@section('lead')
{{ $appName }} is published by Kulmiss. You can delete your account and data at any time.
@endsection

@section('content')
<div class="box">
    <h2>In the app</h2>
    <ol>
        <li>Open {{ $appName }} and sign in.</li>
        <li>Go to <b>Settings</b>.</li>
        <li>Tap <b>Delete account</b> and confirm.</li>
    </ol>
</div>

<div class="box">
    <h2>Without the app</h2>
    Email <a href="mailto:info@kulmiss.com?subject=Delete%20my%20{{ rawurlencode($appName) }}%20account">info@kulmiss.com</a>
    from the email you sign in with, asking us to delete your account. We'll do it within 7 days and reply to confirm.
</div>

<div class="box">
    <h2>What gets deleted</h2>
    <ul>
        <li>Your profile: name, photo and phone number.</li>
        <li>Your flashcard sets, cards, images and posts.</li>
        <li>Your study progress, achievements, likes and notifications.</li>
        <li>Any {{ $appName }} Plus time you have left, and your payment history.</li>
    </ul>
    It happens right away and can't be undone.
</div>
@endsection
