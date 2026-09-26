<?php

namespace App\Support;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

/**
 * LOGGING POLICY
 * --------------
 * Production logs get read when something is already wrong, so every line has
 * to earn its place. Four levels, and nothing else:
 *
 *   fail()   Something broke. Always written. Carries app_id / user_id /
 *            route / ip plus a TRIMMED trace — a 60-frame dump per exception
 *            is what makes a production log unreadable and expensive, and the
 *            top few frames are where the bug is. Returns the 500 response, so
 *            a catch block is one line.
 *
 *   note()   A business event worth keeping forever: an account created,
 *            points minted. Low volume by nature — if it fires on every
 *            request it isn't a note, it's a debug().
 *
 *   warn()   Nothing broke, but an operator would want to see it: a
 *            cross-app submission, a missing config row, a replayed
 *            request. These stay ON in production — they're the point.
 *
 *   debug()  Development narration ("transaction opened", "token issued").
 *            Dropped in production at the call site, so it doesn't depend on
 *            LOG_LEVEL being set correctly on the box.
 *
 * Messages are prefixed [SCOPE] so the log is greppable by endpoint, and ids
 * go in the context ARRAY, never interpolated into the message — interpolated
 * ids make every line unique and defeat aggregation and alerting.
 */
trait ApiLogging
{
    /**
     * The context every line carries. Written once so no endpoint can forget
     * app_id — without it a multi-app log can't be read at all.
     */
    private function ctx(Request $request, array $extra = []): array
    {
        return array_merge([
            'app_id'  => $request->input('validated_app_id'),
            'user_id' => $request->user()?->id,
            'route'   => $request->path(),
            'ip'      => $request->ip(),
        ], $extra);
    }

    /**
     * Logs a throwable and returns the 500 the client sees.
     *
     * The client never receives $e->getMessage(): a stack-derived message can
     * carry table names, file paths and query fragments, and it reaches every
     * user of the app.
     */
    private function fail(
        Request $request,
        string $scope,
        \Throwable $e,
        array $extra = [],
        string $message = 'Internal server error'
    ): JsonResponse {
        Log::error("[$scope] " . $e->getMessage(), $this->ctx($request, array_merge($extra, [
            'exception' => class_basename($e),
            'at'        => basename($e->getFile()) . ':' . $e->getLine(),
            'trace'     => $this->trace($e),
        ])));

        return response()->json([
            'status'  => false,
            'message' => $message,
        ], 500);
    }

    /** Business event. Rare by definition, kept in production. */
    private function note(Request $request, string $scope, string $message, array $extra = []): void
    {
        Log::info("[$scope] $message", $this->ctx($request, $extra));
    }

    /** Operator-visible. Stays on in production. */
    private function warn(Request $request, string $scope, string $message, array $extra = []): void
    {
        Log::warning("[$scope] $message", $this->ctx($request, $extra));
    }

    /** Development narration. Compiled out of production at the call site. */
    private function debug(Request $request, string $scope, string $message, array $extra = []): void
    {
        if (app()->isProduction()) {
            return;
        }

        Log::debug("[$scope] $message", $this->ctx($request, $extra));
    }

    /** First few frames, on one line, so an error entry stays scannable. */
    private function trace(\Throwable $e): string
    {
        $frames = array_slice(explode("\n", $e->getTraceAsString()), 0, 6);

        return implode(' | ', array_map(
            static fn($f) => trim(preg_replace('/^#\d+\s+/', '', $f)),
            $frames
        ));
    }
}