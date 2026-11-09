<?php

use App\Models\Post;
use App\Models\StudySet;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

/**
 * Share links use a random code (/s/aB3xK9pQ2m) instead of the id, so
 * "anyone with the link" sets and posts can't be found by counting ids.
 *
 * link_accesses remembers who opened a link-only item with its code, so
 * they can keep opening it by id afterwards (saved, recent, leaderboards).
 * People who already use such items today are added here, so nobody
 * loses access to something they had.
 */
return new class extends Migration
{
    public function up(): void
    {
        foreach (['study_sets', 'posts'] as $table) {
            Schema::table($table, function (Blueprint $t) {
                $t->string('share_code', 16)->nullable()->unique()->after('id');
            });

            // Every existing row gets its code (deleted ones too).
            DB::table($table)->whereNull('share_code')->orderBy('id')->select('id')
                ->chunkById(500, function ($rows) use ($table) {
                    foreach ($rows as $row) {
                        DB::table($table)->where('id', $row->id)
                            ->update(['share_code' => self::code($table)]);
                    }
                });
        }

        Schema::create('link_accesses', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->string('accessible_type');
            $t->unsignedBigInteger('accessible_id');
            $t->timestamp('created_at')->nullable();

            $t->unique(['user_id', 'accessible_type', 'accessible_id'], 'link_accesses_unique');
            $t->index(['accessible_type', 'accessible_id']);
        });

        $this->backfillAccess();
    }

    public function down(): void
    {
        Schema::dropIfExists('link_accesses');

        foreach (['study_sets', 'posts'] as $table) {
            Schema::table($table, function (Blueprint $t) {
                $t->dropUnique(['share_code']);
                $t->dropColumn('share_code');
            });
        }
    }

    /** 10 letters/digits, at least one letter (so it never looks like an id). */
    private static function code(string $table): string
    {
        do {
            $code = Str::random(10);
        } while (ctype_digit($code) || DB::table($table)->where('share_code', $code)->exists());

        return $code;
    }

    /** Current users of link-only sets and posts keep their access. */
    private function backfillAccess(): void
    {
        $setType  = (new StudySet)->getMorphClass();
        $postType = (new Post)->getMorphClass();
        $now      = now();

        $linkSets = DB::table('study_sets')->where('visible_to', 'people_with_link')->select('id');

        $setSources = [
            DB::table('study_set_bookmarks')->select('user_id', 'study_set_id as item_id')->whereIn('study_set_id', $linkSets),
            DB::table('study_sessions')->select('user_id', 'study_set_id as item_id')->whereIn('study_set_id', $linkSets),
            DB::table('match_scores')->select('user_id', 'study_set_id as item_id')->whereIn('study_set_id', $linkSets),
            DB::table('speed_round_scores')->select('user_id', 'study_set_id as item_id')->whereIn('study_set_id', $linkSets),
            DB::table('flashcard_progress')->join('flashcards', 'flashcards.id', '=', 'flashcard_progress.flashcard_id')
                ->select('flashcard_progress.user_id', 'flashcards.study_set_id as item_id')
                ->whereIn('flashcards.study_set_id', $linkSets),
            DB::table('flashcard_bookmarks')->join('flashcards', 'flashcards.id', '=', 'flashcard_bookmarks.flashcard_id')
                ->select('flashcard_bookmarks.user_id', 'flashcards.study_set_id as item_id')
                ->whereIn('flashcards.study_set_id', $linkSets),
        ];

        $postSources = [
            DB::table('post_likes')->select('user_id', 'post_id as item_id')
                ->whereIn('post_id', DB::table('posts')->where('visible_to', 'people_with_link')->select('id')),
        ];

        foreach ([[$setType, $setSources], [$postType, $postSources]] as [$type, $sources]) {
            foreach ($sources as $query) {
                // Distinct (user, item) pairs only: small even when the source is big.
                $query->distinct()->get()->chunk(1000)->each(function ($rows) use ($type, $now) {
                    DB::table('link_accesses')->insertOrIgnore($rows->map(fn ($r) => [
                        'user_id'         => $r->user_id,
                        'accessible_type' => $type,
                        'accessible_id'   => $r->item_id,
                        'created_at'      => $now,
                    ])->values()->all());
                });
            }
        }
    }
};
