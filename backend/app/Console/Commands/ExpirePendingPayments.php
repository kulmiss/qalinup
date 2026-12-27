<?php

namespace App\Console\Commands;

use App\Models\Payment;
use App\Services\PaymentService;
use Illuminate\Console\Command;

/**
 * Pending for 15+ minutes with no webhook = the user never approved
 * (abandoned or timed out), so no money was taken. Mark it failed.
 * If a late webhook still says APPROVED, it is turned to paid anyway.
 */
class ExpirePendingPayments extends Command
{
    protected $signature = 'payments:expire-pending {--minutes=15}';

    protected $description = 'Mark payments stuck on pending as failed';

    public function handle(PaymentService $payments): int
    {
        $count = 0;

        Payment::where('status', 'pending')
            ->where('created_at', '<', now()->subMinutes((int) $this->option('minutes')))
            ->each(function (Payment $payment) use ($payments, &$count) {
                if ($payments->markFailed($payment, 'Expired: no answer from phone')) {
                    $count++;
                }
            });

        $this->info("Expired {$count} pending payment(s).");

        return self::SUCCESS;
    }
}
