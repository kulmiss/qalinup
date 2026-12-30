<?php

namespace Tests\Feature;

use App\Models\Config;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Tests\TestCase;

/** What the app shows when a card of a set or the photos of a post are refused. */
class CardMessagesTest extends TestCase
{
    use RefreshDatabase;

    private function message(string $locale, array $second): string
    {
        return $this->asAppUser(User::factory()->create())
            ->withHeader('X-App-Locale', $locale)
            ->postJson('/api/v1/study-sets', [
                'title' => 'Cells', 'visible_to' => 'everyone', 'editable_by' => 'just_me',
                'flashcards' => [['term' => 'a', 'definition' => 'b'], $second],
            ])->assertStatus(422)->json('message');
    }

    public function test_the_message_names_the_card(): void
    {
        $empty = ['term' => '', 'definition' => 'd'];
        $this->assertSame('The term of card 2 field is required.', $this->message('en', $empty));
        $this->assertSame('Ereyga kaarka 2 waa loo baahan yahay.', $this->message('so', $empty));

        $long = ['term' => 'c', 'definition' => str_repeat('d', 5001)];
        $this->assertSame('The definition of card 2 field must not be greater than 5000 characters.', $this->message('en', $long));
        $this->assertStringStartsWith('Macnaha kaarka 2 ', $this->message('so', $long));
    }

    public function test_too_many_photos_is_said_in_somali(): void
    {
        Config::updateOrCreate(['key' => 'post_max_images'], ['value' => '1']);
        Config::flushMemo();

        $photo = fn () => UploadedFile::fake()->image('a.jpg');
        $this->asAppUser(User::factory()->create())
            ->withHeader('X-App-Locale', 'so')
            ->post('/api/v1/posts', ['images' => [$photo(), $photo()]])
            ->assertStatus(422)
            ->assertJsonPath('message', 'Waxaad ku dari kartaa ilaa 1 sawir.');
    }
}
