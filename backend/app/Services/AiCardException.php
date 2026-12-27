<?php

namespace App\Services;

/** Why the AI made no cards. The code is the HTTP status for the app. */
class AiCardException extends \RuntimeException
{
    /** The file has no text, or can't be read. */
    public static function unreadable(string $why, ?array $usage = null): self
    {
        return new self($why, 422, $usage);
    }

    /** The AI is down, too slow, or gave a broken answer. */
    public static function unavailable(string $why, ?array $usage = null): self
    {
        return new self($why, 503, $usage);
    }

    /** @param array{0: ?int, 1: ?int}|null $usage tokens in / out, when we were billed */
    private function __construct(string $why, int $code, public readonly ?array $usage)
    {
        parent::__construct($why, $code);
    }
}
