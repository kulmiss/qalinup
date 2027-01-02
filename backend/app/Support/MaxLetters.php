<?php

namespace App\Support;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

/**
 * "max" for long texts, counted like the app does: a letter with its marks
 * (بِ) and an emoji (👨‍👩‍👧) are one letter. For columns of type text only.
 */
class MaxLetters implements ValidationRule
{
    /** A text column holds 65,535 bytes. */
    private const MAX_BYTES = 60000;

    public function __construct(private int $max)
    {
    }

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (! is_string($value) || mb_strlen($value) <= $this->max) {
            return;
        }

        // false = not valid UTF-8
        $letters = strlen($value) > self::MAX_BYTES ? false : preg_match_all('/\X/u', $value);
        if ($letters === false || $letters > $this->max) {
            $fail('validation.max.string')->translate(['max' => $this->max]);
        }
    }
}
