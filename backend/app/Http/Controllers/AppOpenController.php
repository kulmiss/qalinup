<?php

namespace App\Http\Controllers;

/**
 * GET /open, /open/plus — the button in emails.
 *
 * With the app installed (and the new build with the /open link), Android
 * opens the app straight away and this page is never seen. Otherwise this
 * page hands the link to the app, or sends the user to Google Play.
 * ?lang=so shows it in Somali (SetUserLocale).
 */
class AppOpenController extends Controller
{
    public function __invoke(?string $target = null)
    {
        $path = 'open' . ($target ? '/' . $target : '');

        return view('open', [
            'path'     => $path,
            'package'  => config('app.android_package'),
            'storeUrl' => config('app.play_store_url'),
        ]);
    }
}
