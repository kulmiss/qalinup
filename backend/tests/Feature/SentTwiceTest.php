<?php

namespace Tests\Feature;

use App\Models\Post;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

/**
 * Slow internet: the post was saved, but the answer never reached the phone,
 * so the person taps "Post" again. That must not make a second post, and a
 * name change must not say it was refused.
 */
class SentTwiceTest extends TestCase
{
    use RefreshDatabase;

    private const ID = '0b8f3c1e-5a57-4c55-9a39-2f6d1f0c7e11';

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        $this->asAppUser(User::factory()->create());
    }

    private function send(array $more = [])
    {
        return $this->post('/api/v1/posts', $more + ['body' => 'Hello', 'client_id' => self::ID]);
    }

    public function test_the_same_post_sent_again_gives_the_first_one(): void
    {
        $photo = fn () => ['images' => [UploadedFile::fake()->image('a.jpg', 20, 20)]];

        $first = $this->send($photo())->assertCreated()->json('data.id');
        $files = Storage::disk('public')->allFiles();
        $again = $this->send($photo())->assertSuccessful()->assertJsonPath('status', true);

        $this->assertSame($first, $again->json('data.id'));
        $this->assertCount(1, $again->json('data.images'));
        $this->assertSame(1, Post::count());
        $this->assertSame($files, Storage::disk('public')->allFiles());
    }

    public function test_without_an_id_every_post_is_new_as_before(): void
    {
        $this->send(['client_id' => null])->assertCreated();
        $this->send(['client_id' => null])->assertCreated();

        $this->assertSame(2, Post::count());
    }

    public function test_somebody_elses_id_never_gives_their_post(): void
    {
        $this->send()->assertCreated();
        $this->asAppUser($other = User::factory()->create());

        $this->send()->assertCreated()->assertJsonPath('data.user_id', $other->id);
        $this->assertSame(2, Post::count());
    }

    public function test_a_post_that_was_not_saved_can_be_sent_again(): void
    {
        $this->send(['body' => ''])->assertStatus(422);
        $this->send()->assertCreated();
        $this->assertSame(1, Post::count());
    }

    public function test_a_strange_id_is_refused(): void
    {
        $this->send(['client_id' => 'x'])->assertStatus(422);
        $this->send(['client_id' => ['a']])->assertStatus(422);
    }

    public function test_the_one_name_change_sent_again_is_done_not_refused(): void
    {
        $this->asAppUser($me = User::factory()->create(['name' => 'Old Name']));
        $send = fn (string $name) => $this->postJson('/api/v1/user/name', ['name' => $name]);

        $send('New Name')->assertJsonPath('status', true);
        $send('New  Name ')->assertJsonPath('status', true)->assertJsonPath('data.can_change_name', false);
        $send('Other Name')->assertJsonPath('status', false);
        $this->assertSame('New Name', $me->fresh()->name);
    }

    public function test_a_class_made_twice_in_a_row_is_one_class(): void
    {
        $this->asAppUser($me = User::factory()->create());
        $make = fn (string $name) => $this->postJson('/api/v1/classes', ['name' => $name])->assertCreated()->json('data.id');

        $first = $make('Biology');
        $this->assertSame($first, $make('Biology'));
        $this->assertNotSame($first, $make('Chemistry'));
        $this->assertSame(2, $me->ownedClasses()->count());

        // Deleted, or made much later: a new one.
        $this->deleteJson("/api/v1/classes/{$first}")->assertOk();
        $this->assertNotSame($first, $second = $make('Biology'));
        $this->travel(5)->minutes();
        $this->assertNotSame($second, $make('Biology'));
    }
}
