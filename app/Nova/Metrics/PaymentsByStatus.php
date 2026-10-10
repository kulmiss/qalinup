<?php

namespace App\Nova\Metrics;

use App\Models\Payment;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Partition;
use Laravel\Nova\Metrics\PartitionResult;

class PaymentsByStatus extends Partition
{
    use CachesForFiveMinutes;

    public $name = 'Payments by Status';

    public function calculate(NovaRequest $request): PartitionResult
    {
        return $this->count($request, Payment::class, groupBy: 'status')
            ->label(fn ($value) => ucfirst((string) $value))
            ->colors([
                'paid'    => '#22c55e',
                'pending' => '#f59e0b',
                'failed'  => '#ef4444',
            ]);
    }
}
