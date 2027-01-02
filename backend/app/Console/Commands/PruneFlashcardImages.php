<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;

/**
 * Deletes flashcard images that no card uses (uploaded to a draft that
 * was discarded, or replaced before saving). Only files older than
 * --days are touched, so open drafts keep their images.
 *
 *   php artisan flashcards:prune-images
 *   php artisan flashcards:prune-images --dry-run
 */
class PruneFlashcardImages extends Command
{
    protected $signature = 'flashcards:prune-images
                            {--days=30 : Only delete files older than this}
                            {--dry-run : List what would be deleted}';

    protected $description = 'Delete flashcard images no card uses';

    public function handle(): int
    {
        $disk = Storage::disk('public');
        $cutoff = now()->subDays((int) $this->option('days'))->getTimestamp();
        $dryRun = (bool) $this->option('dry-run');

        // Old enough files only.
        $old = array_values(array_filter(
            $disk->allFiles('flashcards'),
            fn($path) => $disk->lastModified($path) < $cutoff,
        ));

        $deleted = 0;

        foreach (array_chunk($old, 500) as $chunk) {
            // Query the table directly so cards of soft-deleted sets
            // (restorable) still count as "used".
            $used = DB::table('flashcards')
                ->whereIn('image_path', $chunk)
                ->pluck('image_path')
                ->all();

            $unused = array_values(array_diff($chunk, $used));
            if (!$unused) {
                continue;
            }

            if ($dryRun) {
                foreach ($unused as $path) {
                    $this->line($path);
                }
            } else {
                $disk->delete($unused);
            }
            $deleted += count($unused);
        }

        $msg = ($dryRun ? 'Would delete' : 'Deleted') . " {$deleted} orphan flashcard images";
        $this->info($msg);
        if (!$dryRun) {
            Log::info('FLASHCARD_IMAGES_PRUNE', ['deleted' => $deleted, 'checked' => count($old)]);
        }

        return self::SUCCESS;
    }
}