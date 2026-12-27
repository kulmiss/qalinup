<?php

namespace App\Mail;

/** To a user who opens the app again after a long break. */
class WelcomeBackMail extends UserMail
{
    protected bool $canUnsubscribe = true;

    protected function key(): string
    {
        return 'welcome_back';
    }
}
