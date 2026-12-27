<?php

namespace App\Support;

/**
 * The words of the daily study reminder. Picks one message for a person
 * from what we know about them, and changes it every day so it never
 * feels like the same robot nagging.
 *
 * Texts live in lang/{en,so}/reminders.php and come out in the current
 * app language, so call it inside UserLocale::run($user, ...).
 *
 * $ctx keys: name, app, day (day of year), user_id, streak (days in a row
 * up to yesterday), set (['id','title','mastered','total'] or null),
 * new (bool: joined < 7 days ago and never studied), away (days since
 * last seen), goal_left (cards to go for today's goal, 0 = none).
 *
 * Returns ['icon','title','body','set_id'].
 */
class ReminderMessages
{
    public static function pick(array $ctx): array
    {
        $msg  = self::message($ctx);
        $left = (int) ($ctx['goal_left'] ?? 0);
        if ($left > 0) {
            $msg['body'] .= ' ' . __('reminders.goal_left', ['count' => $left]);
        }

        return $msg;
    }

    private static function message(array $ctx): array
    {
        $streak = (int) ($ctx['streak'] ?? 0);
        $set    = $ctx['set'] ?? null;
        $seed   = (int) ($ctx['day'] ?? 0) + (int) ($ctx['user_id'] ?? 0);

        $replace = [
            'name'   => $ctx['name'] ?: __('reminders.friend'),
            'app'    => $ctx['app'],
            'streak' => $streak,
            'next'   => $streak + 1,
        ];

        // 1. A streak about to break: the strongest reason to come back.
        if ($streak >= 2) {
            return self::one('streak', $seed, $replace);
        }

        // 2. Brand new and never studied: a warm first step.
        if (!empty($ctx['new'])) {
            return self::one('new', $seed, $replace);
        }

        // 3. A set they were studying: pick up where they left off
        //    (every other day, so the generic ones get a turn too).
        if ($set && $seed % 2 === 0) {
            $replace['title']    = mb_strimwidth((string) $set['title'], 0, 40, '…');
            $replace['mastered'] = (int) $set['mastered'];
            $replace['total']    = (int) $set['total'];
            $replace['left']     = max(0, (int) $set['total'] - (int) $set['mastered']);

            $body = $set['total'] > 0 && $set['mastered'] > 0
                ? __('reminders.set_progress', $replace)
                : __('reminders.set_resume', $replace);

            return ['set_id' => (int) $set['id']] + self::one('set', $seed, $replace, $body);
        }

        // 4. Fun everyday nudges.
        return self::one('daily', $seed, $replace);
    }

    /** One option of a group, the same all day for this person. */
    private static function one(string $group, int $seed, array $replace, ?string $body = null): array
    {
        $options = (array) __("reminders.{$group}");
        $i = $seed % max(1, count($options));

        $icon  = (string) __("reminders.{$group}.{$i}.icon");
        $title = (string) __("reminders.{$group}.{$i}.title", $replace);
        $body ??= (string) __("reminders.{$group}.{$i}.body", $replace);

        return ['icon' => $icon, 'title' => "{$icon} {$title}", 'body' => $body, 'set_id' => null];
    }
}
