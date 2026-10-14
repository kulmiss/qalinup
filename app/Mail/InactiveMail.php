<?php

namespace App\Mail;

use App\Models\User;

/** To a user who hasn't opened the app for a while (emails:inactive). */
class InactiveMail extends UserMail
{
    protected bool $canUnsubscribe = true;

    public function __construct(User $user, public int $days)
    {
        parent::__construct($user);
    }

    protected function key(): string
    {
        return 'inactive';
    }

    protected function replace(): array
    {
        return parent::replace() + ['days' => $this->days];
    }
}
