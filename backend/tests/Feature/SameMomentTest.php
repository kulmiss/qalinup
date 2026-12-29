<?php

namespace Tests\Feature;

use App\Models\DeviceToken;
use App\Models\Flashcard;
use App\Models\FlashcardBookmark;
use App\Models\FlashcardProgress;
use App\Models\GameRun;
use App\Models\MatchScore;
use App\Models\Post;
use App\Models\PostLike;
use App\Models\Report;
use App\Models\SpeedRoundScore;
use App\Models\StudySet;
use App\Models\StudySetBookmark;
use App\Models\User;
use App\Models\UserBlock;
use App\Models\UserDevice;
use App\Models\UserNotification;
use App\Services\LeaderboardNotifier;
use Illuminate\Database\Events\TransactionRolledBack;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Event;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * The app sends a request again when the answer is slow, so two copies can
 * run at the same moment. The slower one must find the row the other made,
 * not crash on the unique index.
 */
class SameMomentTest extends TestCase
{
    use RefreshDatabase;

    private User $me;
    private StudySet $set;
    private Flashcard $card;

    protected function setUp(): void
    {
        parent::setUp();
        $this->me = User::factory()->create();
        $this->set = StudySet::create(['user_id' => $this->me->id, 'title' => 'Biology', 'visible_to' => 'everyone']);
        $this->card = Flashcard::create(['study_set_id' => $this->set->id, 'term' => 'a', 'definition' => 'b', 'position' => 0]);
        $this->mock(LeaderboardNotifier::class)->shouldIgnoreMissing();
    }

    /** Just before this request adds its row, the other copy adds the same one. */
    private function otherCopyFirst(string $model, array $row): void
    {
        $done = $again = false;
        $add = fn () => DB::table((new $model)->getTable())->insert($row + ['created_at' => now(), 'updated_at' => now()]);
        $model::creating(function () use (&$done, &$again, $add) {
            if (! $done) {
                $done = true;
                $add();
                // It's the other request's row: undoing this one doesn't remove it.
                Event::listen(TransactionRolledBack::class, function () use (&$again, $add) {
                    if (! $again) {
                        $again = true;
                        $add();
                    }
                });
            }
        });
    }

    private function gameRun(string $mode, int $secondsAgo, ?int $seconds = null): string
    {
        $run = GameRun::start($this->me->id, $this->set->id, $mode, $seconds);
        $run->update(['started_ms' => (int) round(microtime(true) * 1000) - $secondsAgo * 1000]);

        return $run->token;
    }

    public function test_card_progress(): void
    {
        $this->otherCopyFirst(FlashcardProgress::class, [
            'user_id' => $this->me->id, 'flashcard_id' => $this->card->id, 'status' => 'mastered',
        ]);

        $this->asAppUser($this->me)
            ->postJson('/api/v1/flashcards/progress', ['results' => [['id' => $this->card->id, 'known' => false]]])
            ->assertOk();

        $this->assertDatabaseCount('flashcard_progress', 1);
        $this->assertSame('learning', FlashcardProgress::first()->status);
    }

    public function test_phone_check_in(): void
    {
        $this->otherCopyFirst(UserDevice::class, ['user_id' => $this->me->id, 'device_uid' => 'phone-1']);

        $this->asAppUser($this->me)
            ->postJson('/api/v1/devices/info', ['device_uid' => 'phone-1', 'model' => 'A05'])
            ->assertOk();

        $this->assertSame(['A05'], UserDevice::pluck('model')->all());
    }

    public function test_match_score(): void
    {
        $this->otherCopyFirst(MatchScore::class, [
            'user_id' => $this->me->id, 'study_set_id' => $this->set->id, 'time_ms' => 30000, 'plays' => 1,
        ]);

        $this->asAppUser($this->me)
            ->postJson("/api/v1/study-sets/{$this->set->id}/match-scores", ['time_ms' => 19500, 'run' => $this->gameRun('match', 20)])
            ->assertOk()
            ->assertJsonPath('new_best', true);

        $this->assertDatabaseHas('match_scores', ['time_ms' => 19500, 'plays' => 2]);
    }

    public function test_speed_round_score(): void
    {
        $this->otherCopyFirst(SpeedRoundScore::class, [
            'user_id' => $this->me->id, 'study_set_id' => $this->set->id, 'seconds' => 30, 'score' => 80, 'correct' => 6, 'best_streak' => 6, 'plays' => 1,
        ]);

        $this->asAppUser($this->me)
            ->postJson("/api/v1/study-sets/{$this->set->id}/speed-round-scores", [
                'seconds' => 30, 'score' => 50, 'correct' => 5, 'wrong' => 0, 'best_streak' => 5, 'run' => $this->gameRun('speed', 31, 30),
            ])
            ->assertOk()
            ->assertJsonPath('new_best', false);

        $this->assertDatabaseHas('speed_round_scores', ['score' => 80, 'plays' => 2]);
    }

    public function test_reset_progress(): void
    {
        // No model here: the other copy resets right after this one looked.
        $done = false;
        DB::listen(function ($query) use (&$done) {
            if (! $done && str_contains($query->sql, 'study_set_resets') && str_starts_with($query->sql, 'select')) {
                $done = true;
                DB::table('study_set_resets')->insert(['user_id' => $this->me->id, 'study_set_id' => $this->set->id, 'reset_at' => now()]);
            }
        });

        $this->asAppUser($this->me)->deleteJson("/api/v1/study-sets/{$this->set->id}/progress")->assertOk();

        $this->assertDatabaseCount('study_set_resets', 1);
    }

    /** On, off and on again very fast: the other row is made and gone in between. */
    #[DataProvider('switches')]
    public function test_a_row_that_comes_and_goes(string $model, string $url, array $body, array $row): void
    {
        $other = User::factory()->create();
        $set = StudySet::create(['user_id' => $other->id, 'title' => 'Maths', 'visible_to' => 'everyone']);
        $ids = [
            'ME' => $this->me->id, 'OTHER' => $other->id, 'SET' => $set->id,
            'CARD' => Flashcard::create(['study_set_id' => $set->id, 'term' => 'a', 'definition' => 'b', 'position' => 0])->id,
            'POST' => Post::create(['user_id' => $other->id, 'body' => 'hi', 'visible_to' => 'everyone'])->id,
        ];
        $fill = fn (array $values) => array_map(fn ($v) => $ids[$v] ?? $v, $values);

        $done = false;
        $model::creating(function ($new) use (&$done, $fill, $row) {
            if (! $done) {
                $done = true;
                // Undone together with the first try, so it's gone when we look for it.
                DB::table($new->getTable())->insert($fill($row));
            }
        });

        $this->asAppUser($this->me)->postJson('/api/v1/'.strtr($url, $ids), $fill($body))->assertSuccessful();
        $this->assertTrue($done);
        $this->assertDatabaseHas((new $model)->getTable(), $fill(array_diff_key($row, ['reason' => 0, 'status' => 0])));
    }

    public static function switches(): array
    {
        return [
            'like'         => [PostLike::class, 'posts/POST/like', [], ['post_id' => 'POST', 'user_id' => 'ME']],
            'notification' => [UserNotification::class, 'posts/POST/like', [], ['user_id' => 'OTHER', 'actor_id' => 'ME', 'type' => 'post_like', 'post_id' => 'POST']],
            'saved set'    => [StudySetBookmark::class, 'study-sets/SET/bookmark', [], ['study_set_id' => 'SET', 'user_id' => 'ME']],
            'star'         => [FlashcardBookmark::class, 'flashcards/CARD/bookmark', [], ['flashcard_id' => 'CARD', 'user_id' => 'ME']],
            'block'        => [UserBlock::class, 'users/OTHER/block', [], ['blocker_id' => 'ME', 'blocked_id' => 'OTHER']],
            'report'       => [Report::class, 'reports', ['type' => 'set', 'id' => 'SET', 'reason' => 'spam'],
                ['reporter_id' => 'ME', 'reportable_type' => StudySet::class, 'reportable_id' => 'SET', 'reason' => 'spam', 'status' => 'pending']],
            'push token'   => [DeviceToken::class, 'devices', ['token' => 'tok'], ['token' => 'tok', 'user_id' => 'ME']],
        ];
    }
}
