<?php

// Email texts (English). Somali: lang/so/emails.php
// Placeholders: :name :app :plan :date :amount :days

return [
    'hi'     => 'Hi :name,',
    'friend' => 'friend',
    'thanks' => 'The :app team',

    'welcome' => [
        'subject' => 'Welcome to :app, :name! 🎉',
        'heading' => 'Welcome to :app!',
        'intro'   => "You just joined :app, the easiest way to get ready for your exams with flashcards and fun study games. Here's what you can do:",
        'points'  => [
            'Create flashcard sets, or study sets made by other students.',
            'Play Match, Test and Speed Round to remember faster.',
            'Earn achievements and climb the leaderboards.',
        ],
        'button'  => 'Start studying',
        'outro'   => 'Small steps every day make a big difference on exam day. Good luck!',
    ],

    'welcome_back' => [
        'subject' => 'Welcome back, :name! 👋',
        'heading' => 'Good to see you again!',
        'intro'   => 'We missed you. Your sets and progress are right where you left them.',
        'points'  => [
            'Pick up a set you were studying.',
            'Try a quick 60-second Speed Round.',
            'See the new sets other students shared.',
        ],
        'button'  => 'Continue studying',
        'outro'   => 'A few minutes a day is all it takes. Keep going!',
    ],

    'plus' => [
        'subject'     => "You're now :app Plus 💎",
        'heading'     => 'Welcome to :app Plus!',
        'intro'       => 'Thank you for your support, :name. Your :plan plan is active until :date.',
        'intro_short' => 'Thank you for your support, :name. Your :plan plan is now active.',
        'points'      => [
            'No ads, anywhere in the app.',
            'Unlimited plays of every study game.',
            'Plus-only badges on your profile.',
        ],
        'receipt'     => 'Payment: :amount · :phone · Ref :reference',
        'button'      => 'Open :app',
        'outro'       => 'Extra time is added on top of your remaining days whenever you renew.',
    ],

    'inactive' => [
        'subject' => 'Your cards miss you, :name 📚',
        'heading' => "It's been a while!",
        'intro'   => "You haven't studied on :app for :days days. Just 5 minutes today keeps what you learned fresh for your exams.",
        'points'  => [
            'Review 10 cards with Flashcards.',
            'Beat your best time in Match.',
            'Keep your study streak going.',
        ],
        'button'  => 'Study for 5 minutes',
        'outro'   => 'Exams come fast. A little every day beats a lot at the last minute.',
    ],

    'footer'      => "You're getting this email because you have a :app account.",
    'unsubscribe' => "Don't want these reminders? Unsubscribe",

    'unsubscribed' => [
        'title' => 'You are unsubscribed',
        'body'  => "You won't get reminder emails from :app anymore. You'll still get important emails about your account and payments.",
    ],
    // The page behind the email button (/open), if the app didn't open by itself.
    'open' => [
        'title'  => 'Open :app',
        'body'   => "Opening :app… If it doesn't open, tap the button below.",
        'button' => 'Open :app',
        'store'  => 'Get :app on Google Play',
    ],
];
