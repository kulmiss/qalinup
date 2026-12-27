<?php

// Daily study reminder texts (English). Somali: lang/so/reminders.php
// Each group must have the same number of options in both languages.
// Placeholders: :name :app :streak :next :title :mastered :total :left

return [
    'friend' => 'friend',

    // A streak about to break.
    'streak' => [
        ['icon' => '🔥', 'title' => "Don't lose your :streak-day streak, :name!", 'body' => 'Just 2 minutes today keeps the fire burning. Your cards are waiting 👀'],
        ['icon' => '🔥', 'title' => ':streak days in a row! Make it :next', 'body' => "You're on fire, :name. One quick round keeps the streak alive 💪"],
        ['icon' => '⏰', 'title' => 'Your :streak-day streak ends at midnight', 'body' => "Save it with a 1-minute review, :name. You've come too far to stop now 🚀"],
    ],

    // Brand new, never studied.
    'new' => [
        ['icon' => '👋', 'title' => 'Welcome to :app, :name!', 'body' => 'Pick any set and flip a few cards. It only takes a minute 🚀'],
        ['icon' => '✨', 'title' => 'Your first study session is waiting', 'body' => 'Start small: 5 cards today, exam hero tomorrow 🎓'],
    ],

    // A set they were studying.
    'set' => [
        ['icon' => '📚', 'title' => '":title" misses you!'],
        ['icon' => '🎯', 'title' => 'Finish ":title" today?'],
    ],
    'set_progress' => "You've mastered :mastered of :total cards. Only :left to go 💪",
    'set_resume'   => 'Pick up right where you left off. Just a few cards 👆',

    // Added after any message when today's goal isn't reached yet.
    'goal_left' => '🎯 :count cards to reach your goal today.',

    // Fun everyday nudges.
    'daily' => [
        ['icon' => '🧠', 'title' => 'Your brain called…', 'body' => 'It wants a quick 5-minute workout, :name. Flip some cards? 💪'],
        ['icon' => '⚡', 'title' => "60 seconds. That's all.", 'body' => 'Play a Speed Round and see how many you get right ⏱️'],
        ['icon' => '🎯', 'title' => "Today's mission: 10 cards", 'body' => 'Small steps every day = big wins on exam day 📈'],
        ['icon' => '🌙', 'title' => 'Before you sleep…', 'body' => 'Review 5 cards now. Your brain saves them while you sleep 😴'],
        ['icon' => '🏆', 'title' => 'The leaderboard is moving!', 'body' => 'Others are playing Match right now. Can you beat them? 🥇'],
        ['icon' => '📖', 'title' => "Exams don't wait", 'body' => 'But a quick study session can change everything. Open :app ✨'],
        ['icon' => '👀', 'title' => 'Psst… :name', 'body' => 'New flashcard sets were shared today. Come take a look 🔎'],
        ['icon' => '🚀', 'title' => 'Level up in 2 minutes', 'body' => "A tiny bit of study every day beats one big cram. Let's go!"],
        ['icon' => '💡', 'title' => 'Did you know?', 'body' => 'Students who review a little every day remember way more. Try it today 🧠'],
        ['icon' => '🎮', 'title' => 'Study, but make it a game', 'body' => 'Match, quiz or Speed Round. Pick one and have some fun 🎉'],
    ],
];
