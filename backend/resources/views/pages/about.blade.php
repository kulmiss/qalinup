@extends('pages.layout')

@section('title')
About us
@endsection
@section('heading')
About {{ $appName }}
@endsection
@section('lead')
{{ $appName }} helps students learn faster with flashcards, quizzes and study games, built for exam preparation.
@endsection

@section('content')
<div class="box">
    <h2>What you can do</h2>
    <ul>
        <li>Create flashcard sets with text and images, or study sets made by others.</li>
        <li>Practise with Flashcards, Test, Match, True or False, Memory and Speed Round.</li>
        <li>Track your progress card by card and earn achievements.</li>
        <li>Share posts and sets with classmates.</li>
    </ul>
</div>

<div class="box">
    <h2>Our mission</h2>
    Make studying simple, fun and available to every student, so you walk into your exams ready.
</div>

<div class="box">
    <h2>Who we are</h2>
    {{ $appName }} is made by <b>Kulmiss</b>, a team building learning apps for students in Somalia. We also publish other free educational apps on Google Play.
</div>

<p class="footer-note">Questions or ideas? Email us at <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
@endsection
