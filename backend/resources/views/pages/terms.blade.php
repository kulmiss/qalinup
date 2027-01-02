@extends('pages.layout')

@section('title')
Terms of Use
@endsection
@section('heading')
Terms of Use
@endsection
@section('lead')
Last updated: October 7, 2026. These terms apply to the {{ $appName }} app, published by Kulmiss. By using {{ $appName }} you agree to them.
@endsection

@section('content')
<div class="box">
    <h2>Your account</h2>
    <ul>
        <li>You must be 13 or older to use {{ $appName }}.</li>
        <li>You sign in with your Google account and are responsible for what happens on your account.</li>
        <li>You can change your name once. Your payment phone number can be set only once.</li>
    </ul>
</div>

<div class="box">
    <h2>Your content</h2>
    You own the sets, cards, images and posts you create. By making them public or sharing a link, you allow {{ $appName }} to show them to other users. You can edit or delete your content at any time.
</div>

<div class="box">
    <h2>What's not allowed</h2>
    <ul>
        <li>Nudity, sexual content, violence or hate speech.</li>
        <li>Bullying, harassment or threats.</li>
        <li>Spam, scams or misleading content.</li>
        <li>Content you don't have the right to share, such as copied exam papers or other people's work.</li>
        <li>Trying to hack, overload or misuse the app.</li>
    </ul>
    Use the Report button to tell us about content that breaks these rules. We may remove content and suspend or delete accounts that break them.
</div>

<div class="box">
    <h2>{{ $appName }} Plus</h2>
    <ul>
        <li>{{ $appName }} Plus is a paid plan that unlocks premium features.</li>
        <li>You pay with mobile money (EVC Plus, ZAAD or SAHAL). Each payment adds time on top of what you have left.</li>
        <li>{{ $appName }} Plus does not renew automatically.</li>
        <li>Payments are not refundable, except when required by law or when a payment went through but Plus wasn't activated. Contact us in that case.</li>
    </ul>
</div>

<div class="box">
    <h2>The service</h2>
    We work to keep {{ $appName }} running and accurate, but it's provided "as is". Study content is created by users, so we can't guarantee it's correct. {{ $appName }} is a study aid and doesn't guarantee exam results. We may change or stop features at any time.
</div>

<div class="box">
    <h2>Ending your account</h2>
    You can delete your account at any time from Settings → Delete account. See <a href="/delete-account">ilays.kulmiss.com/delete-account</a>.
</div>

<div class="box">
    <h2>Privacy</h2>
    How we handle your data is explained in our <a href="/privacy">Privacy Policy</a>.
</div>

<div class="box">
    <h2>Changes</h2>
    We may update these terms. We'll change the date above and, for important changes, let you know in the app. Using {{ $appName }} after a change means you accept the new terms.
</div>

<p class="footer-note">Questions? Email us at <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
@endsection
