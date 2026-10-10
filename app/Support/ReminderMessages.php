<?php

namespace App\Support;

/**
 * The words of the daily study reminder. Picks one message for a person
 * from what we know about them, and changes it every day so it never
 * feels like the same robot nagging.
 *
 * $ctx keys: name, app, day (day of year), user_id, streak (days in a row
 * up to yesterday), set (['id','title','mastered','total'] or null),
 * new (bool: joined < 7 days ago and never studied), away (days since
 * last seen).
 *
 * Returns ['icon','title','body','set_id'].
 */
class ReminderMessages
{
    public static function pick(array $ctx): array
    {
        $name   = $ctx['name'] ?: 'friend';
        $app    = $ctx['app'];
        $streak = (int) ($ctx['streak'] ?? 0);
        $set    = $ctx['set'] ?? null;
        $seed   = (int) ($ctx['day'] ?? 0) + (int) ($ctx['user_id'] ?? 0);

        // 1. A streak about to break: the strongest reason to come back.
        if ($streak >= 2) {
            return self::one($seed, [
                ['🔥', "Don't lose your {$streak}-day streak, {$name}!", 'Just 2 minutes today keeps the fire burning. Your cards are waiting 👀'],
                ['🔥', "{$streak} days in a row! Make it " . ($streak + 1), "You're on fire, {$name}. One quick round keeps the streak alive 💪"],
                ['⏰', "Your {$streak}-day streak ends at midnight", "Save it with a 1-minute review, {$name}. You've come too far to stop now 🚀"],
            ]);
        }

        // 2. Brand new and never studied: a warm first step.
        if (!empty($ctx['new'])) {
            return self::one($seed, [
                ['👋', "Welcome to {$app}, {$name}!", 'Pick any set and flip a few cards. It only takes a minute 🚀'],
                ['✨', 'Your first study session is waiting', "Start small: 5 cards today, exam hero tomorrow 🎓"],
            ]);
        }

        // 3. A set they were studying: pick up where they left off
        //    (every other day, so the generic ones get a turn too).
        if ($set && $seed % 2 === 0) {
            $title = mb_strimwidth((string) $set['title'], 0, 40, '…');
            $left = max(0, (int) $set['total'] - (int) $set['mastered']);
            $progress = $set['total'] > 0 && $set['mastered'] > 0
                ? "You've mastered {$set['mastered']} of {$set['total']} cards. Only {$left} to go 💪"
                : 'Pick up right where you left off. Just a few cards 👆';

            return ['set_id' => (int) $set['id']] + self::one($seed, [
                ['📚', "\"{$title}\" misses you!", $progress],
                ['🎯', "Finish \"{$title}\" today?", $progress],
            ]);
        }

        // 4. Fun everyday nudges.
        return self::one($seed, [
            ['🧠', 'Your brain called…', "It wants a quick 5-minute workout, {$name}. Flip some cards? 💪"],
            ['⚡', '60 seconds. That\'s all.', 'Play a Speed Round and see how many you get right ⏱️'],
            ['🎯', "Today's mission: 10 cards", 'Small steps every day = big wins on exam day 📈'],
            ['🌙', 'Before you sleep…', 'Review 5 cards now. Your brain saves them while you sleep 😴'],
            ['🏆', 'The leaderboard is moving!', 'Others are playing Match right now. Can you beat them? 🥇'],
            ['📖', "Exams don't wait", "But a quick study session can change everything. Open {$app} ✨"],
            ['👀', "Psst… {$name}", 'New flashcard sets were shared today. Come take a look 🔎'],
            ['🚀', 'Level up in 2 minutes', 'A tiny bit of study every day beats one big cram. Let\'s go!'],
            ['💡', 'Did you know?', 'Students who review a little every day remember way more. Try it today 🧠'],
            ['🎮', 'Study, but make it a game', 'Match, quiz or Speed Round. Pick one and have some fun 🎉'],
        ]);
    }

    /** One of $options, the same all day for this person. */
    private static function one(int $seed, array $options): array
    {
        [$icon, $title, $body] = $options[$seed % count($options)];

        return ['icon' => $icon, 'title' => "{$icon} " . ltrim(str_replace($icon, '', $title)), 'body' => $body, 'set_id' => null];
    }
}
