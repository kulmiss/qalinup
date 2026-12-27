<?php

namespace Tests\Feature;

use App\Models\Post;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class FeedPagingTest extends TestCase
{
    use RefreshDatabase;

    public function test_items_made_in_the_same_second_are_never_skipped_or_repeated(): void
    {
        $author = User::factory()->create();
        $viewer = User::factory()->create();
        $second = now()->subHour()->startOfSecond();

        for ($i = 0; $i < 23; $i++) {
            Post::create(['user_id' => $author->id, 'body' => "Post {$i}", 'visible_to' => 'everyone']);
            StudySet::create(['user_id' => $author->id, 'title' => "Set {$i}", 'visible_to' => 'everyone']);
        }
        DB::table('posts')->update(['created_at' => $second]);
        DB::table('study_sets')->update(['created_at' => $second]);

        $seen = [];
        $before = null;
        for ($page = 0; $page < 20; $page++) {
            $url = '/api/v1/feed?type=all&limit=7' . ($before ? '&before=' . urlencode($before) : '');
            $data = $this->asAppUser($viewer)->getJson($url)->assertOk()->json('data');

            foreach ($data['items'] as $item) {
                $key = $item['type'] . '-' . ($item['post']['id'] ?? $item['set']['id']);
                $this->assertArrayNotHasKey($key, $seen, "{$key} shown twice");
                $seen[$key] = true;
            }

            $before = $data['next_before'];
            if ($before === null) {
                break;
            }
        }

        $this->assertCount(46, $seen, 'every post and set appears exactly once');
    }
}
