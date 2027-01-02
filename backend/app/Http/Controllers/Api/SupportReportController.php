<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\SupportReport;
use App\Support\MaxLetters;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;

/**
 * POST /support/report — a problem report the user chose to send.
 */
class SupportReportController extends Controller
{
    /** Cap the stored report so a bad client can't bloat the table. */
    private const REPORT_MAX_BYTES = 65536; // 64 KB

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'note'   => ['required', 'string', 'min:5', new MaxLetters(1000)],
            'report' => ['nullable', 'array'],
            // Read below as text: anything else is refused, not crashed on.
            'report.logs'                => ['nullable', 'string'],
            'report.device'              => ['nullable', 'array'],
            'report.device.app_version'  => ['nullable', 'string', 'max:32'],
            'report.device.platform'     => ['nullable', 'string', 'max:16'],
            'report.device.model'        => ['nullable', 'string', 'max:64'],
        ]);

        // The whole report as sent: $data only keeps the fields with a rule
        // above, and would lose the rest (phone state, OS version, ...).
        $report = $request->input('report') ?? [];

        // Trim the logs if they're huge, then cap the whole thing.
        $logs = (string) Arr::get($report, 'logs', '');
        if (strlen($logs) > 20000) {
            // Can cut an emoji or arrow in half: drop the broken half.
            $report['logs'] = preg_replace('/^[\x80-\xBF]+/', '', substr($logs, -20000));
        }
        if (strlen(json_encode($report)) > self::REPORT_MAX_BYTES) {
            // Keep the useful summary, drop the logs if still too big.
            unset($report['logs']);
        }

        SupportReport::create([
            'user_id'     => $request->user()->id,
            'note'        => $data['note'],
            'report'      => $report ?: null,
            'app_version' => Arr::get($report, 'device.app_version'),
            'platform'    => Arr::get($report, 'device.platform'),
            'model'       => Arr::get($report, 'device.model'),
            'country'     => $this->country($request),
            'status'      => 'open',
        ]);

        return response()->json([
            'status'  => true,
            'message' => 'Report received',
        ]);
    }

    private function country(Request $request): ?string
    {
        $code = strtoupper((string) $request->header('CF-IPCountry'));

        return preg_match('/^[A-Z]{2}$/', $code) && $code !== 'XX' ? $code : null;
    }
}