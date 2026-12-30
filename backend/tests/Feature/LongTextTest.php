<?php

namespace Tests\Feature;

use App\Models\Post;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/**
 * The app counts letters the way people see them: "بِ" and 👨‍👩‍👧 are one.
 * The server counted 2 and 5, and refused a text the app said was fine.
 */
class LongTextTest extends TestCase
{
    use RefreshDatabase;

    private const LETTERS = ['a', 'ب', 'بِ', '👍🏽', '👨‍👩‍👧'];

    private function sent(string $url, array $body, string $locale = 'en'): TestResponse
    {
        return $this->asAppUser(User::factory()->create())
            ->withHeader('X-App-Locale', $locale)->postJson("/api/v1/{$url}", $body);
    }

    public function test_a_post_of_1000_letters_is_fine_with_any_letters(): void
    {
        foreach (self::LETTERS as $letter) {
            $text = str_repeat($letter, 1000);
            $id = $this->sent('posts', ['body' => $text])->assertSuccessful()->json('data.id');
            $this->assertSame($text, Post::find($id)->body, $letter);
            $this->sent('posts', ['body' => $text . 'a'])->assertStatus(422);
        }
    }

    public function test_so_is_a_report_and_a_message_to_support(): void
    {
        $post = Post::create(['user_id' => User::factory()->create()->id, 'body' => 'x', 'visible_to' => 'everyone']);
        foreach (self::LETTERS as $letter) {
            $report = ['type' => 'post', 'id' => $post->id, 'reason' => 'other'];
            $this->sent('reports', $report + ['details' => str_repeat($letter, 501)])->assertStatus(422);
            $this->sent('support/report', ['note' => str_repeat($letter, 1000)])->assertSuccessful();
            $this->sent('support/report', ['note' => str_repeat($letter, 1001)])->assertStatus(422);
        }
        $this->sent('reports', $report + ['details' => str_repeat('بِ', 500)])->assertSuccessful();
    }

    public function test_the_message_is_the_same_as_before(): void
    {
        $long = ['body' => str_repeat('a', 1001)];
        $this->sent('posts', $long)->assertJsonPath('errors.body.0', 'The body field must not be greater than 1000 characters.');
        $this->assertStringContainsString('ugu badnaan 1000 xaraf', $this->sent('posts', $long, 'so')->json('errors.body.0'));
    }

    public function test_one_letter_with_thousands_of_marks_and_broken_text_are_refused(): void
    {
        $this->sent('posts', ['body' => 'a' . str_repeat("\u{0301}", 60000)])->assertStatus(422);
        $this->sent('posts', ['body' => ['a']])->assertStatus(422);
    }
}
