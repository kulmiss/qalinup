<?php

namespace Tests\Feature;

use App\Models\Post;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Screen readers need one <main> and one top heading per page
 * (checked with axe-core: 0 violations; this keeps it that way).
 */
class PageStructureTest extends TestCase
{
    use RefreshDatabase;

    public function test_public_pages_have_main_and_one_top_heading(): void
    {
        $owner = User::factory()->create();
        $set = StudySet::create(['user_id' => $owner->id, 'title' => 'Biology', 'visible_to' => 'everyone']);
        $post = Post::create(['user_id' => $owner->id, 'body' => 'Hello', 'visible_to' => 'everyone']);

        $urls = ['/', '/faq', '/about', '/terms', '/privacy', '/delete-account', '/open',
            '/terms?lang=so', '/faq?lang=so', "/s/{$set->share_code}", "/p/{$post->share_code}", "/u/{$owner->id}"];

        foreach ($urls as $url) {
            $html = $this->get($url)->assertOk()->getContent();

            $this->assertSame(1, substr_count($html, '<main'), "{$url}: one <main>");
            $topHeadings = preg_match_all('/<h1[\s>]|aria-level="1"/', $html);
            $this->assertSame(1, $topHeadings, "{$url}: one top heading");
        }
    }
}
