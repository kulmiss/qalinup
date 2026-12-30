<?php

namespace Tests\Feature;

use App\Models\Post;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ShareCodeTest extends TestCase
{
    use RefreshDatabase;

    private function set(User $owner, string $visibleTo): StudySet
    {
        return StudySet::create(['user_id' => $owner->id, 'title' => "A {$visibleTo} set", 'visible_to' => $visibleTo]);
    }

    public function test_new_sets_and_posts_get_a_random_share_code(): void
    {
        $owner = User::factory()->create();
        $set = $this->set($owner, 'everyone');
        $post = Post::create(['user_id' => $owner->id, 'body' => 'Hi', 'visible_to' => 'everyone']);

        foreach ([$set->share_code, $post->share_code] as $code) {
            $this->assertSame(10, strlen($code));
            $this->assertFalse(ctype_digit($code), 'a code never looks like an id');
        }
        $this->assertNotSame($set->share_code, $this->set($owner, 'everyone')->share_code);
    }

    public function test_link_only_set_cannot_be_opened_by_guessing_its_id(): void
    {
        $set = $this->set(User::factory()->create(), 'people_with_link');

        $this->asAppUser(User::factory()->create())
            ->getJson("/api/v1/study-sets/{$set->id}")
            ->assertNotFound();
    }

    public function test_link_only_set_opens_with_its_code_and_then_by_id(): void
    {
        $set = $this->set(User::factory()->create(), 'people_with_link');
        $friend = User::factory()->create();

        $this->asAppUser($friend)->getJson("/api/v1/study-sets/{$set->share_code}")
            ->assertOk()
            ->assertJsonPath('data.id', $set->id);

        // Opened with the link once: saved, recent and leaderboards work by id.
        $this->asAppUser($friend)->getJson("/api/v1/study-sets/{$set->id}")->assertOk();
    }

    public function test_owner_and_public_sets_open_by_id(): void
    {
        $owner = User::factory()->create();
        $linkSet = $this->set($owner, 'people_with_link');
        $public = $this->set($owner, 'everyone');

        $this->asAppUser($owner)->getJson("/api/v1/study-sets/{$linkSet->id}")->assertOk();
        $this->asAppUser(User::factory()->create())->getJson("/api/v1/study-sets/{$public->id}")->assertOk();
    }

    public function test_private_set_never_opens_for_others_even_with_the_code(): void
    {
        $set = $this->set(User::factory()->create(), 'just_me');

        $this->asAppUser(User::factory()->create())
            ->getJson("/api/v1/study-sets/{$set->share_code}")
            ->assertNotFound();
    }

    public function test_your_own_link_still_opens_for_you_after_you_made_it_private(): void
    {
        $me = User::factory()->create();
        $set = $this->set($me, 'just_me');
        $post = Post::create(['user_id' => $me->id, 'body' => 'Mine', 'visible_to' => 'just_me']);

        foreach (["study-sets/{$set->share_code}", "posts/{$post->share_code}"] as $link) {
            $this->asAppUser($me)->getJson("/api/v1/{$link}")->assertOk();
            $this->asAppUser(User::factory()->create())->getJson("/api/v1/{$link}")->assertNotFound();
        }
        $this->assertDatabaseCount('link_accesses', 0);
    }

    public function test_link_only_post_needs_its_code(): void
    {
        $post = Post::create(['user_id' => User::factory()->create()->id, 'body' => 'Secret', 'visible_to' => 'people_with_link']);
        $friend = User::factory()->create();

        $this->asAppUser($friend)->getJson("/api/v1/posts/{$post->id}")->assertNotFound();
        $this->asAppUser($friend)->getJson("/api/v1/posts/{$post->share_code}")->assertOk();
        $this->asAppUser($friend)->getJson("/api/v1/posts/{$post->id}")->assertOk();
    }

    public function test_share_page_needs_the_code_for_link_only_sets(): void
    {
        $set = $this->set(User::factory()->create(), 'people_with_link');

        $this->get("/s/{$set->id}")->assertNotFound();
        $this->get("/s/{$set->share_code}")->assertOk();
    }

    public function test_old_numeric_links_still_work_for_public_sets(): void
    {
        $set = $this->set(User::factory()->create(), 'everyone');

        $this->get("/s/{$set->id}")->assertOk();
    }
}
