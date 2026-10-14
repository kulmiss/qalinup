<?php

namespace App\Mail;

/** To a brand-new user, right after their first sign-in. */
class WelcomeMail extends UserMail
{
    protected function key(): string
    {
        return 'welcome';
    }
}
