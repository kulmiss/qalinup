<?php

namespace Tests\Feature;

use App\Models\Flashcard;
use App\Models\Payment;
use App\Models\Plan;
use App\Models\Post;
use App\Models\PostImage;
use App\Models\StudySet;
use App\Models\Subscription;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Illuminate\Testing\TestResponse;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** Saving and deleting in the admin panel (Nova). */
class AdminEditTest extends TestCase
{
    use RefreshDatabase;

    private User $student;
    private Plan $plan;
    private Subscription $sub;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        $admin = User::factory()->create();
        $admin->forceFill(['is_admin' => true])->save();
        $this->actingAs($admin);

        $this->student = User::factory()->create(['photo' => 'users/me.jpg']);
        $this->plan = Plan::create(['name' => 'Month', 'price' => 1, 'days' => 30, 'is_active' => true]);
        $payment = Payment::create(['user_id' => $this->student->id, 'plan_id' => $this->plan->id, 'phone' => '615000000', 'amount' => 1, 'status' => 'paid']);
        $this->sub = Subscription::create(['user_id' => $this->student->id, 'plan_id' => $this->plan->id, 'payment_id' => $payment->id]);
    }

    private function remove(string $resource, int $id, string $how = ''): TestResponse
    {
        return $this->deleteJson("/nova-api/{$resource}{$how}?resources[]={$id}");
    }

    private function picture(string $path): string
    {
        Storage::disk('public')->put($path, 'x');

        return $path;
    }

    private function postWithPicture(): Post
    {
        $post = Post::create(['user_id' => $this->student->id, 'body' => 'hi', 'image_path' => $this->picture('posts/a.jpg'), 'visible_to' => 'everyone']);
        PostImage::create(['post_id' => $post->id, 'path' => $this->picture('posts/b.jpg'), 'position' => 1]);

        return $post;
    }

    private function setWithPicture(): StudySet
    {
        $set = StudySet::create(['user_id' => $this->student->id, 'title' => 'Biology', 'visible_to' => 'everyone']);
        Flashcard::create(['study_set_id' => $set->id, 'term' => 'a', 'definition' => 'b', 'position' => 0, 'image_path' => $this->picture('cards/c.jpg')]);

        return $set;
    }

    public function test_a_user_who_paid_can_be_deleted_with_everything(): void
    {
        $this->picture('users/me.jpg');
        $this->postWithPicture()->delete(); // in the bin: also goes
        $this->setWithPicture();

        $this->remove('users', $this->student->id)->assertOk();

        $this->assertNull(User::find($this->student->id));
        $this->assertDatabaseCount('payments', 0);
        $this->assertDatabaseCount('subscriptions', 0);
        $this->assertSame([], Storage::disk('public')->allFiles());
    }

    public function test_deleting_for_good_removes_the_pictures(): void
    {
        $post = $this->postWithPicture();
        $set = $this->setWithPicture();

        $this->remove('posts', $post->id)->assertOk();
        $this->remove('study-sets', $set->id)->assertOk();
        $this->assertCount(3, Storage::disk('public')->allFiles(), 'can still be restored');

        $this->remove('posts', $post->id, '/force')->assertOk();
        $this->remove('study-sets', $set->id, '/force')->assertOk();
        $this->assertSame([], Storage::disk('public')->allFiles());
    }

    public function test_deleting_a_card_removes_its_picture(): void
    {
        $card = $this->setWithPicture()->flashcards()->first();
        $copy = $card->replicate();
        $copy->save();

        $this->remove('flashcards', $card->id)->assertOk();
        $this->assertCount(1, Storage::disk('public')->allFiles(), 'the other card uses it');
        $this->remove('flashcards', $copy->id)->assertOk();
        $this->assertSame([], Storage::disk('public')->allFiles());
    }

    public function test_a_plan_people_paid_for_stays(): void
    {
        $unused = Plan::create(['name' => 'Year', 'price' => 9, 'days' => 365, 'is_active' => true]);

        $this->remove('plans', $this->plan->id)->assertOk();
        $this->remove('plans', $unused->id)->assertOk();

        $this->assertSame([$this->plan->id], Plan::pluck('id')->all());
    }

    public function test_a_subscription_moved_to_another_user(): void
    {
        $other = User::factory()->create();
        $this->assertTrue($this->student->fresh()->is_premium);

        $this->sub->update(['user_id' => $other->id]);

        $this->assertTrue($other->fresh()->is_premium);
        $this->assertFalse($this->student->fresh()->is_premium);
    }

    /** MySQL refuses these: the admin must see why, not an error page. */
    #[DataProvider('impossibleValues')]
    public function test_impossible_values_get_a_message(string $resource, string $field, mixed $value): void
    {
        $this->postJson("/nova-api/{$resource}?editing=true&editMode=create", [$field => $value])
            ->assertJsonValidationErrorFor($field);
    }

    public static function impossibleValues(): array
    {
        return [
            ['achievements', 'position', ''],
            ['achievements', 'position', -1],
            ['achievements', 'position', 70000],
            ['achievements', 'goal', 99999999999],
            ['plans', 'price', 99999999],
            ['plans', 'days', 99999999999],
            ['sponsored-ads', 'priority', ''],
            ['sponsored-ads', 'priority', 70000],
            ['sponsored-ads', 'url', 'https://example.com/'.str_repeat('a', 300)],
            ['sponsored-ads', 'ends_at', '2099-01-01T00:00:00Z'],
            ['subscriptions', 'ends_at', '2099-01-01T00:00:00Z'],
            ['users', 'premium_until', '2099-01-01T00:00:00Z'],
            ['users', 'status', ''],
            ['support-reports', 'note', ''],
        ];
    }

    public function test_a_subscription_keeps_its_dates(): void
    {
        $this->putJson("/nova-api/subscriptions/{$this->sub->id}?editing=true&editMode=update", ['starts_at' => '', 'ends_at' => ''])
            ->assertJsonValidationErrors(['starts_at', 'ends_at']);
    }
}
