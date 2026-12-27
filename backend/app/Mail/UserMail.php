<?php

namespace App\Mail;

use App\Models\Config;
use App\Models\User;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Mail\Mailables\Headers;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Str;

/**
 * Base for the emails sent to users. Texts come from lang/{en,so}/emails.php
 * under the key() group, in the user's app language (EmailService sets it).
 * All emails share resources/views/emails/message.blade.php.
 */
abstract class UserMail extends Mailable
{
    /** Reminder-type emails get an unsubscribe link (welcome back, inactive). */
    protected bool $canUnsubscribe = false;

    public function __construct(public User $user)
    {
    }

    /** Group in lang/xx/emails.php: welcome, welcome_back, plus, inactive. */
    abstract protected function key(): string;

    /** Values for the :placeholders. Children add their own. */
    protected function replace(): array
    {
        $first = Str::of((string) $this->user->name)->trim()->explode(' ')->first();

        return [
            'name' => $first ?: __('emails.friend'),
            'app'  => Config::appName(),
        ];
    }

    /** First paragraph (children can change it). */
    protected function intro(): string
    {
        return __("emails.{$this->key()}.intro", $this->replace());
    }

    /** Where the button opens in the app: '' = home, 'plus' = Plus. */
    protected function target(): string
    {
        return '';
    }

    /**
     * Button link: https://…/open[/target]. With the app installed Android
     * opens it straight in the app; otherwise the /open page sends the
     * user to the app or to Google Play.
     */
    protected function buttonUrl(): string
    {
        $path = '/open' . ($this->target() !== '' ? '/' . $this->target() : '');

        return rtrim((string) config('app.url'), '/') . $path . '?lang=' . app()->getLocale();
    }

    /** Small grey line under the button, e.g. a receipt. */
    protected function note(): ?string
    {
        return null;
    }

    public function envelope(): Envelope
    {
        return new Envelope(subject: __("emails.{$this->key()}.subject", $this->replace()));
    }

    public function content(): Content
    {
        $r = $this->replace();
        $k = "emails.{$this->key()}";

        return new Content(
            view: 'emails.message',
            with: [
                'app'         => $r['app'],
                'heading'     => __("$k.heading", $r),
                'hi'          => __('emails.hi', $r),
                'intro'       => $this->intro(),
                'points'      => (array) __("$k.points", [], app()->getLocale()),
                'button'      => __("$k.button", $r),
                'url'         => $this->buttonUrl(),
                'note'        => $this->note(),
                'outro'       => __("$k.outro", $r),
                'thanks'      => __('emails.thanks', $r),
                'footer'      => __('emails.footer', $r),
                'unsubscribe' => $this->canUnsubscribe ? $this->unsubscribeUrl() : null,
                'unsubscribeText' => __('emails.unsubscribe'),
            ],
        );
    }

    /** One-click unsubscribe for Gmail / Outlook on reminder emails. */
    public function headers(): Headers
    {
        if (!$this->canUnsubscribe) {
            return new Headers();
        }

        return new Headers(text: [
            'List-Unsubscribe'      => '<' . $this->unsubscribeUrl() . '>',
            'List-Unsubscribe-Post' => 'List-Unsubscribe=One-Click',
        ]);
    }

    protected function unsubscribeUrl(): string
    {
        return URL::signedRoute('email.unsubscribe', ['user' => $this->user->id]);
    }
}
