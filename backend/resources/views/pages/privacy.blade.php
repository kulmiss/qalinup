@extends('pages.layout')

@section('title')
Privacy Policy
@endsection
@section('heading')
Privacy Policy
@endsection
@section('lead')
Last updated: October 7, 2026. {{ $appName }} is published by Kulmiss. This policy explains what data the {{ $appName }} app collects and how we use it.
@endsection

@section('content')
<div class="box">
    <h2>What we collect</h2>
    <ul>
        <li><b>Google account info:</b> your name, email address and profile photo when you sign in with Google.</li>
        <li><b>Content you create:</b> flashcard sets, cards, images, posts, topics, likes, bookmarks and reports.</li>
        <li><b>Study progress:</b> which cards you know or are still learning, and your study activity.</li>
        <li><b>Phone number:</b> if you buy {{ $appName }} Plus, the mobile money number (EVC Plus, ZAAD or SAHAL) you pay with.</li>
        <li><b>Payment records:</b> amount, date and status of your {{ $appName }} Plus payments. We never see your PIN.</li>
        <li><b>Device data:</b> a notification token (to send you notifications), and crash reports and basic usage statistics through Firebase.</li>
    </ul>
</div>

<div class="box">
    <h2>How we use it</h2>
    <ul>
        <li>To run your account and show your sets, posts and progress.</li>
        <li>To show your public sets and posts to other users, based on the visibility you choose.</li>
        <li>To process {{ $appName }} Plus payments.</li>
        <li>To send notifications, for example when someone likes your post.</li>
        <li>To fix crashes, improve the app and review reported content.</li>
    </ul>
</div>

<div class="box">
    <h2>Who we share it with</h2>
    <ul>
        <li><b>Other users:</b> your name, photo and anything you make public.</li>
        <li><b>Google / Firebase:</b> sign-in, notifications, crash reports and analytics.</li>
        <li><b>Mobile money provider</b> (EVC Plus, ZAAD, SAHAL): your phone number and payment amount, to process payments.</li>
    </ul>
    We do not sell your data and we do not show third-party ads.
</div>

<div class="box">
    <h2>Security</h2>
    All data is sent over encrypted connections (HTTPS) and stored on secured servers.
</div>

<div class="box">
    <h2>Keeping and deleting your data</h2>
    We keep your data while your account exists. You can delete your account at any time from Settings → Delete account, or see
    <a href="/delete-account">ilays.kulmiss.com/delete-account</a>. Payment records are kept only as long as the law requires.
</div>

<div class="box">
    <h2>Children</h2>
    {{ $appName }} is for users aged 13 and over. We do not knowingly collect data from children under 13. If you believe a child under 13 is using {{ $appName }}, contact us and we will delete the account.
</div>

<div class="box">
    <h2>Changes</h2>
    We may update this policy. We'll change the date above and, for important changes, let you know in the app.
</div>

<p class="footer-note">Questions? Email us at <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
@endsection
