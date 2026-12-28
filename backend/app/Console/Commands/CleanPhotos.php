<?php

namespace App\Console\Commands;

use App\Support\PhotoPrivacy;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Storage;

/**
 * Removes hidden notes (GPS place, phone model) from photos that were
 * uploaded before this was done for every new photo. Safe to run again.
 *
 *   php artisan photos:clean --dry-run
 *   php artisan photos:clean
 */
class CleanPhotos extends Command
{
    protected $signature = 'photos:clean {--dry-run : Only count, change nothing}';

    protected $description = 'Remove GPS place and other hidden notes from uploaded photos';

    public function handle(): int
    {
        $disk    = Storage::disk('public');
        $dryRun  = (bool) $this->option('dry-run');
        $files   = [...$disk->allFiles('posts'), ...$disk->allFiles('flashcards')];
        $cleaned = 0;

        foreach ($files as $file) {
            if ($dryRun) {
                $data = (string) $disk->get($file);
                $cleaned += PhotoPrivacy::clean($data) !== $data ? 1 : 0;
            } else {
                $cleaned += PhotoPrivacy::cleanFile($disk->path($file)) ? 1 : 0;
            }
        }

        $this->info(($dryRun ? 'Would clean ' : 'Cleaned ') . $cleaned . ' of ' . count($files) . ' photos.');

        return self::SUCCESS;
    }
}
