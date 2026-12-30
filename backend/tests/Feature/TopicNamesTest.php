<?php

namespace Tests\Feature;

use App\Models\StudySet;
use App\Models\Topic;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** Topics and names in other alphabets. */
class TopicNamesTest extends TestCase
{
    use RefreshDatabase;

    /** @return array<int, string> topic names of the new set */
    private function setWith(array $topics): array
    {
        $id = $this->asAppUser(User::factory()->create())->postJson('/api/v1/study-sets', [
            'title'      => 'My set',
            'visible_to' => 'everyone',
            'editable_by' => 'just_me',
            'topics'     => $topics,
            'flashcards' => [['term' => 'a', 'definition' => 'b'], ['term' => 'c', 'definition' => 'd']],
        ])->assertSuccessful()->json('data.id');

        return StudySet::findOrFail($id)->topics->pluck('name')->all();
    }

    public static function topics(): array
    {
        return [
            'Amharic'          => ['ታሪክ'],
            'Chinese'          => ['历史'],
            'Arabic'           => ['تاريخ'],
            'Arabic with marks' => ['تَارِيخ'],
            'e + accent'       => ["Cafe\u{301}"],
            // Written in our letters this is 60 long, the column holds 50.
            'long Arabic'      => [str_repeat('خ', 30)],
        ];
    }

    #[DataProvider('topics')]
    public function test_a_topic_in_any_alphabet_is_kept(string $name): void
    {
        $this->assertSame([$name], $this->setWith([$name]));
        // MySQL refuses a longer one, SQLite doesn't.
        $this->assertLessThanOrEqual(50, mb_strlen(Topic::where('name', $name)->value('slug')));

        // The same name again joins the same topic.
        $this->assertSame([$name], $this->setWith([$name]));
        $this->assertSame(1, Topic::where('name', $name)->count());
    }

    public function test_two_amharic_topics_stay_two(): void
    {
        $this->assertCount(2, $this->setWith(['ታሪክ', 'ሒሳብ']));
        $this->assertCount(3, $this->setWith(['Grade 9', 'Grade 9 ታሪክ', 'Grade 9 ሒሳብ']));
    }

    public static function names(): array
    {
        return [
            'Arabic with marks' => ['مُحَمَّد علي', true],
            'e + accent'        => ["Rene\u{301}", true],
            'phone apostrophe'  => ['Ma’ruuf Cali', true],
            'plain'             => ["Ma'ruuf Cali-Xasan Jr.", true],
            'digits'            => ['Ali 123', false],
            'only marks'        => ["\u{301}\u{301}", false],
            'a pile of marks'   => ['Ali' . str_repeat("\u{301}", 20), false],
        ];
    }

    #[DataProvider('names')]
    public function test_a_name_may_have_marks(string $name, bool $ok): void
    {
        $user = User::factory()->create(['name' => 'Before']);
        $this->asAppUser($user)->postJson('/api/v1/user/name', ['name' => $name])
            ->assertOk()->assertJsonPath('status', $ok);
        $this->assertSame($ok ? $name : 'Before', $user->fresh()->name);
    }
}
