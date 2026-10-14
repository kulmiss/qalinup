<?php

namespace App\Http\Middleware;

use App\Support\UserLocale;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpFoundation\Response;

/**
 * The app sends its language in "X-App-Locale: so" (or "en").
 * - This request's texts come back in that language.
 * - It's saved on the user, so later pushes use it too.
 * Old app versions don't send it: nothing changes for them.
 */
class SetUserLocale
{
    public function handle(Request $request, Closure $next): Response
    {
        $locale = UserLocale::normalize($request->header('X-App-Locale'));

        if ($locale) {
            App::setLocale($locale);
        }

        $response = $next($request);

        // After the route ran, so auth:sanctum has found the user
        // (and a fresh login has one too).
        $user = $request->user();
        if ($locale && $user && $user->locale !== $locale) {
            // Plain query: no updated_at bump, no model events.
            DB::table('users')->where('id', $user->id)->update(['locale' => $locale]);
            $user->locale = $locale;
        }

        return $response;
    }
}
