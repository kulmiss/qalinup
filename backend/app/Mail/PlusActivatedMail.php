<?php

namespace App\Mail;

use App\Models\Payment;
use App\Models\User;

/** To a user whose Plus payment went through (also renewals). */
class PlusActivatedMail extends UserMail
{
    public function __construct(User $user, public Payment $payment)
    {
        parent::__construct($user);
    }

    protected function key(): string
    {
        return 'plus';
    }

    protected function replace(): array
    {
        $until = $this->user->premium_until;

        return parent::replace() + [
            'plan' => (string) $this->payment->plan?->name,
            'date' => $until ? $until->format(__('push.date_format')) : '',
        ];
    }

    /** Button opens the Plus membership in the app. */
    protected function target(): string
    {
        return 'plus';
    }

    protected function intro(): string
    {
        return $this->user->premium_until
            ? __('emails.plus.intro', $this->replace())
            : __('emails.plus.intro_short', $this->replace());
    }

    /** Receipt line: amount, phone (last 3 digits) and reference. */
    protected function note(): ?string
    {
        return __('emails.plus.receipt', [
            'amount'    => '$' . number_format((float) $this->payment->amount, 2),
            'phone'     => '***' . substr((string) $this->payment->phone, -3),
            'reference' => (string) $this->payment->reference_id,
        ]);
    }
}
