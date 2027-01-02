<?php

namespace App\Console\Commands;

use App\Support\ReadyPages;
use Illuminate\Console\Command;

class ClearReadyPages extends Command
{
    protected $signature = 'pages:clear';

    protected $description = 'Delete the ready-made website pages (the next visit makes them again)';

    public function handle(): int
    {
        ReadyPages::clear();
        $this->info('Website pages cleared.');

        return self::SUCCESS;
    }
}
