<?php

namespace App\Support;

use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * The website's public pages, kept as ready-made HTML files in public/ready.
 *
 * The first visitor gets the page from Laravel, and it's saved. For the next
 * ones the web server sends the file itself (rule in public/.htaccess), so
 * PHP and the database don't have to start. When a file is missing, or the
 * rule doesn't match, Laravel simply answers as before.
 *
 * The files are deleted when a setting is saved in Nova, by
 * `php artisan optimize:clear` (every deploy), and once an hour.
 */
class ReadyPages
{
    /** URL path => file name. Keep in step with public/.htaccess. */
    public const PAGES = [
        '/'              => 'home',
        'faq'            => 'faq',
        'about'          => 'about',
        'terms'          => 'terms',
        'privacy'        => 'privacy',
        'delete-account' => 'delete-account',
    ];

    public const CACHE_CONTROL = 'max-age=300, public, stale-while-revalidate=86400';

    public static function dir(): string
    {
        return config('app.ready_pages_dir');
    }

    public static function save(Request $request, Response $response): void
    {
        $name = self::PAGES[$request->path()] ?? null;

        if (! config('app.ready_pages')
            || $name === null
            || ! $request->isMethod('GET')
            || $response->getStatusCode() !== 200
            || $request->getQueryString() !== null
            || $request->hasHeader('X-App-Locale')            // the app's own language
            || ! $request->isSecure()
            || $request->getHost() !== parse_url((string) config('app.url'), PHP_URL_HOST) // a faked or second address
        ) {
            return;
        }

        // Written next to it and moved: nobody can get half a page.
        rescue(function () use ($name, $response) {
            $file = self::dir() . "/{$name}.html";
            $temp = $file . '.' . bin2hex(random_bytes(4));
            if (@file_put_contents($temp, $response->getContent()) !== false) {
                @rename($temp, $file) || @unlink($temp);
            }
        }, null, false);
    }

    public static function clear(): void
    {
        foreach (glob(self::dir() . '/*.html*') ?: [] as $file) {
            @unlink($file);
        }
    }
}
