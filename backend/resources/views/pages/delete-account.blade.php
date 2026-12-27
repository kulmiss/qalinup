<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Delete your account – {{ $appName }}</title>
    <meta name="description" content="Delete your account – {{ $appName }}">
    <style>
        body { font-family: system-ui, sans-serif; padding: 16px; line-height: 1.5; max-width: 720px; margin: 0 auto; }
        .box { border: 1px solid #ddd; border-radius: 14px; padding: 14px 16px; margin-bottom: 12px; }
        .box h3 { margin: 0 0 8px; }
        ul, ol { margin: 0; padding-left: 20px; }
        .subtitle { color: #586380; }
    </style>
</head>
<body>
<main>
    <h2 role="heading" aria-level="1">Delete your {{ $appName }} account</h2>
    <p class="subtitle">{{ $appName }} is published by Kulmiss. You can delete your account and data at any time.</p>

    <div class="box">
        <h3 role="heading" aria-level="2">In the app</h3>
        <ol>
            <li>Open {{ $appName }} and sign in.</li>
            <li>Go to <b>Settings</b>.</li>
            <li>Tap <b>Delete account</b> and confirm.</li>
        </ol>
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Without the app</h3>
        Email <a href="mailto:info@kulmiss.com?subject=Delete%20my%20{{ rawurlencode($appName) }}%20account">info@kulmiss.com</a>
        from the email you sign in with, asking us to delete your account. We'll do it within 7 days and reply to confirm.
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">What gets deleted</h3>
        <ul>
            <li>Your profile: name, photo and phone number.</li>
            <li>Your flashcard sets, cards, images and posts.</li>
            <li>Your study progress, achievements, likes and notifications.</li>
            <li>Any {{ $appName }} Plus time you have left, and your payment history.</li>
        </ul>
        It happens right away and can't be undone.
    </div>
</main>
</body>
</html>
