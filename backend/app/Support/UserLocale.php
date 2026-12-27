<?php

namespace App\Support;

use App\Models\User;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\DB;

/**
 * The user's app language ('en' or 'so').
 *
 * Pushes are built outside a request (jobs, scheduler, other users'
 * requests), so wrap the text-building in run() to get it in the
 * receiver's language:
 *
 *   UserLocale::run($userId, fn () => $push->toUser($userId, __('push.x'), ...));
 */
class UserLocale
{
    public const SUPPORTED = ['en', 'so'];
    public const DEFAULT = 'en';

    /** 'so', 'so-SO', 'SO' → 'so'. Anything unknown (or not text, e.g. ?lang[]=) → null. */
    public static function normalize(mixed $value): ?string
    {
        if (! is_string($value)) {
            return null;
        }

        $code = strtolower(substr(trim($value), 0, 2));

        return in_array($code, self::SUPPORTED, true) ? $code : null;
    }

    /** Saved language of a user (id or model). */
    public static function of(User|int|null $user): string
    {
        if ($user instanceof User) {
            // Loaded without the locale column: look it up.
            if (!array_key_exists('locale', $user->getAttributes())) {
                return self::of($user->getKey());
            }

            return self::normalize($user->locale) ?? self::DEFAULT;
        }

        if (!$user) {
            return self::DEFAULT;
        }

        return self::normalize(DB::table('users')->where('id', $user)->value('locale')) ?? self::DEFAULT;
    }

    /** Run $fn with the app switched to the user's language, then switch back. */
    public static function run(User|int|null $user, callable $fn): mixed
    {
        $previous = App::getLocale();
        App::setLocale(self::of($user));

        try {
            return $fn();
        } finally {
            App::setLocale($previous);
        }
    }
}
