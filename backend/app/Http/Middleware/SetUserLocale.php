<?php

namespace App\Http\Middleware;

use App\Support\UserLocale;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Lang;
use Symfony\Component\HttpFoundation\Response;

/**
 * The app sends its language in "X-App-Locale: so" (or "en").
 * Web pages can use ?lang=so instead.
 *
 * - The whole request runs in that language (validation errors too).
 * - Every "message" in the JSON answer is translated with lang/so.json,
 *   so controllers can keep writing plain English.
 * - It's saved on the user, so later pushes use it too.
 *
 * Old app versions don't send it: nothing changes for them.
 */
class SetUserLocale
{
    public function handle(Request $request, Closure $next): Response
    {
        $locale = UserLocale::normalize($request->header('X-App-Locale'))
            ?? UserLocale::normalize($request->query('lang'));

        if ($locale) {
            App::setLocale($locale);
        }

        $response = $next($request);

        if ($response instanceof JsonResponse && App::getLocale() !== 'en') {
            $this->translate($response);
        }

        // After the route ran, so auth:sanctum has found the user.
        $user = $request->user();
        if ($locale && $user && $user->locale !== $locale) {
            // Plain query: no updated_at bump, no model events.
            DB::table('users')->where('id', $user->id)->update(['locale' => $locale]);
            $user->locale = $locale;
        }

        return $response;
    }

    /** Translate "message" at any depth, and the top-level "title" (maintenance / update). */
    private function translate(JsonResponse $response): void
    {
        $data = $response->getData(true);
        if (!is_array($data)) {
            return;
        }

        if (isset($data['title']) && is_string($data['title'])) {
            $data['title'] = $this->line($data['title']);
        }

        array_walk_recursive($data, function (&$value, $key) {
            if ($key === 'message' && is_string($value)) {
                $value = $this->line($value);
            }
        });

        $response->setData($data);
    }

    /** The Somali line for an English text, or the text unchanged. */
    private function line(string $text): string
    {
        if ($text === '' || mb_strlen($text) > 300) {
            return $text;
        }

        // Validation summary: "First error. (and 2 more errors)"
        if (preg_match('/^(.*) \(and (\d+) more errors?\)$/s', $text, $m)) {
            $more = (int) $m[2] === 1 ? '(and :count more error)' : '(and :count more errors)';

            return $this->line($m[1]) . ' ' . __($more, ['count' => $m[2]]);
        }

        $line = Lang::has($text, null, false) ? __($text) : null;

        return is_string($line) ? $line : $text;
    }
}
