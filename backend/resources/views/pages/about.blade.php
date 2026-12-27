<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>About us – {{ $appName }}</title>
    <meta name="description" content="About us – {{ $appName }}">
    <style>
        body { font-family: system-ui, sans-serif; padding: 16px; line-height: 1.5; }
        .box { border: 1px solid #ddd; border-radius: 14px; padding: 14px 16px; margin-bottom: 12px; }
        .box h3 { margin: 0 0 8px; }
        ul { margin: 0; padding-left: 20px; }
    </style>
</head>
<body>
<main>
    <h2 role="heading" aria-level="1">About {{ $appName }}</h2>
    <p class="subtitle">{{ $appName }} helps students learn faster with flashcards, quizzes and study games, built for exam preparation.</p>

    <div class="box">
        <h3 role="heading" aria-level="2">What you can do</h3>
        <ul>
            <li>Create flashcard sets with text and images, or study sets made by others.</li>
            <li>Practise with Flashcards, Test, Match, True or False, Memory and Speed Round.</li>
            <li>Track your progress card by card and earn achievements.</li>
            <li>Share posts and sets with classmates.</li>
        </ul>
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Our mission</h3>
        Make studying simple, fun and available to every student, so you walk into your exams ready.
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Who we are</h3>
        {{ $appName }} is made by <b>Kulmiss</b>, a team building learning apps for students in Somalia. We also publish other free educational apps on Google Play.
    </div>

    <p class="footer-note">Questions or ideas? Email us at <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
</main>
</body>
</html>
