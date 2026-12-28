<?php

namespace App\Http\Middleware;

use App\Support\ReadyPages;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Saves a public page for the next visitors, and lets browsers keep it. */
class ReadyPage
{
    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);

        if ($response->getStatusCode() === 200) {
            $response->headers->set('Cache-Control', ReadyPages::CACHE_CONTROL);
            $response->headers->set('Vary', 'Accept-Encoding, X-App-Locale');
        }
        ReadyPages::save($request, $response);

        return $response;
    }
}
