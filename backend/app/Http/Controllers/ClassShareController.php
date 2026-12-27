<?php

namespace App\Http\Controllers;

use App\Models\Config;
use App\Models\StudyClass;

/**
 * GET /c/{code}: the page behind a class invitation link. With the app
 * installed, Android opens the app's join screen instead.
 *
 * It looks the same for a right and a wrong code, so nobody can use it to
 * find codes; the app says it when a code doesn't work.
 */
class ClassShareController extends Controller
{
    public function __invoke(string $code)
    {
        $code  = StudyClass::cleanCode($code);
        $brand = Config::appName();

        return view('share.class', [
            'code'        => $code,
            'brand'       => $brand,
            'title'       => __('Join my class on :app', ['app' => $brand]),
            'description' => __('Open the app and join with the code :code', ['code' => $code]),
            'url'         => url("/c/{$code}"),
            'path'        => "c/{$code}",
            'image'       => route('og.app'),
            'imageAlt'    => $brand,
            'ogType'      => 'website',
            'openLabel'   => __('Join in the app'),
            'package'     => config('app.android_package'),
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}
