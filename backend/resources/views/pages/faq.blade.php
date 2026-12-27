<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Help & FAQ – {{ $appName }}</title>
    <meta name="description" content="Help & FAQ – {{ $appName }}">
    <style>
        body { font-family: system-ui, sans-serif; padding: 16px; line-height: 1.5; }
        details { border: 1px solid #ddd; border-radius: 14px; padding: 14px 16px; margin-bottom: 12px; }
        summary { font-weight: 700; cursor: pointer; }
        .faq-content { margin-top: 10px; padding-top: 10px; border-top: 1px solid #eee; }
    </style>
</head>
<body>
<main>
    <h2 role="heading" aria-level="1">Help & FAQ</h2>
    <p class="subtitle">Quick answers to the most common questions.</p>

    <details>
        <summary>How do I create a flashcard set?</summary>
        <div class="faq-content">Tap the + button, choose "Flashcard set", give it a title and add your terms and definitions. You can add images to cards too.</div>
    </details>

    <details>
        <summary>What are the study modes?</summary>
        <div class="faq-content">Every set can be studied with Flashcards, Test, Match, True or False, Memory and Speed Round. Your progress is saved card by card.</div>
    </details>

    <details>
        <summary>What is {{ $appName }} Plus?</summary>
        <div class="faq-content">{{ $appName }} Plus unlocks premium features for faster learning. You pay with mobile money (EVC Plus, ZAAD or SAHAL). Each payment adds time on top of what you have left.</div>
    </details>

    <details>
        <summary>Why can't I change my phone number?</summary>
        <div class="faq-content">Your phone number is linked to your account for payments, so it can be set only once. Contact us if you need help.</div>
    </details>

    <details>
        <summary>Can I change my name?</summary>
        <div class="faq-content">Yes, once, from Settings → Name.</div>
    </details>

    <details>
        <summary>How do I delete my account?</summary>
        <div class="faq-content">Go to Settings and tap "Delete account" at the bottom. This removes your profile, sets, posts and progress permanently.</div>
    </details>

    <p class="footer-note">Still need help? Email us at <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
</main>
</body>
</html>
