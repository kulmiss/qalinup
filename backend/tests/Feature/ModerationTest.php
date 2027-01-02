<?php

namespace Tests\Feature;

use App\Models\Post;
use App\Models\Report;
use App\Models\StudySet;
use App\Models\User;
use App\Nova\Actions\DismissReport;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Nova\Fields\ActionFields;
use Tests\TestCase;

/** Reported posts and sets: what comes back, and what stays away. */
class ModerationTest extends TestCase
{
    use RefreshDatabase;

    private function reportedAndHidden(string $type, User $author): Post|StudySet
    {
        $item = $type === 'post'
            ? Post::create(['user_id' => $author->id, 'body' => 'x', 'visible_to' => 'everyone'])
            : StudySet::create(['user_id' => $author->id, 'title' => 'x', 'visible_to' => 'everyone', 'editable_by' => 'just_me']);

        for ($i = 0; $i < 3; $i++) {
            $this->asAppUser(User::factory()->create())
                ->postJson('/api/v1/reports', ['type' => $type, 'id' => $item->id, 'reason' => 'spam'])->assertCreated();
        }
        $this->assertSoftDeleted($item);

        return $item->fresh();
    }

    private function dismissAll(): void
    {
        $this->actingAs(User::factory()->create(['is_admin' => true]));
        (new DismissReport)->handle(new ActionFields(collect(), collect()), Report::all());
    }

    public function test_wrong_reports_bring_the_item_back(): void
    {
        foreach (['post', 'set'] as $type) {
            $item = $this->reportedAndHidden($type, User::factory()->create());
            $this->dismissAll();
            $this->assertNotSoftDeleted($item);
        }
    }

    /** An admin brought it back with "Restore", then its author deleted it. */
    public function test_what_the_author_deleted_never_comes_back(): void
    {
        foreach (['post' => 'posts', 'set' => 'study-sets'] as $type => $url) {
            $author = User::factory()->create();
            $item = $this->reportedAndHidden($type, $author);
            $item->restore();
            $this->asAppUser($author)->deleteJson("/api/v1/{$url}/{$item->id}")->assertOk();

            $this->dismissAll();
            $this->assertSoftDeleted($item);
        }
    }
}
