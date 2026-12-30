<?php

namespace Tests\Feature;

use App\Models\Flashcard;
use App\Models\StudySet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/** Two people, or two phones of one person, change the same set at the same time. */
class EditTogetherTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;
    private User $friend;
    private StudySet $set;
    /** @var int[] cards a, b, c */
    private array $ids;

    protected function setUp(): void
    {
        parent::setUp();
        $this->owner  = User::factory()->create();
        $this->friend = User::factory()->create();
        $this->set = StudySet::create(['user_id' => $this->owner->id, 'title' => 'Cells', 'visible_to' => 'everyone', 'editable_by' => 'everyone']);
        foreach (['a', 'b', 'c'] as $i => $term) {
            $this->ids[] = Flashcard::create(['study_set_id' => $this->set->id, 'term' => $term, 'definition' => $term, 'position' => $i])->id;
        }
    }

    private function card(string $term, ?int $id = null): array
    {
        return ['term' => $term, 'definition' => $term] + ($id ? ['id' => $id] : []);
    }

    /** The 3 cards as loaded, with some of them replaced. */
    private function cards(array $change = []): array
    {
        return array_map(fn ($i) => $this->card($change[$i] ?? ['a', 'b', 'c'][$i], $this->ids[$i]), [0, 1, 2]);
    }

    private function save(User $user, array $cards, array $more = []): TestResponse
    {
        return $this->asAppUser($user)->putJson("/api/v1/study-sets/{$this->set->id}", [
            'title' => 'Cells', 'visible_to' => 'everyone', 'editable_by' => 'everyone', 'flashcards' => $cards,
        ] + $more)->assertOk();
    }

    /** What the app sends with its save: what it had loaded, and what the person didn't touch. */
    private function seen(array $unchanged = [0, 1, 2]): array
    {
        return ['loaded_card_ids' => $this->ids, 'unchanged_card_ids' => array_map(fn ($i) => $this->ids[$i], $unchanged)];
    }

    private function terms(): array
    {
        return $this->set->flashcards()->orderBy('position')->orderBy('id')->pluck('term')->all();
    }

    public function test_cards_the_other_added_stay(): void
    {
        $this->save($this->friend, [...$this->cards(), $this->card('friend 1'), $this->card('friend 2')], $this->seen());
        $answer = $this->save($this->owner, [...$this->cards(), $this->card('mine')], $this->seen());

        $this->assertSame(['a', 'b', 'c', 'mine', 'friend 1', 'friend 2'], $this->terms());
        $this->assertCount(6, $answer->json('data.flashcards'));
        $this->assertSame([0, 1, 2, 3, 4, 5], $this->set->flashcards()->orderBy('position')->pluck('position')->all());
    }

    public function test_a_card_only_the_other_changed_keeps_the_change(): void
    {
        $this->save($this->friend, $this->cards([1 => 'b fixed']), $this->seen([0, 2]));
        $this->save($this->owner, $this->cards([0 => 'a fixed']), $this->seen([1, 2]));

        $this->assertSame(['a fixed', 'b fixed', 'c'], $this->terms());
    }

    public function test_a_card_the_other_removed_stays_away_unless_i_changed_it(): void
    {
        $this->save($this->friend, [$this->card('a', $this->ids[0]), $this->card('x')], $this->seen());
        $this->save($this->owner, $this->cards([2 => 'c fixed']), $this->seen([0, 1]));

        $this->assertSame(['a', 'c fixed', 'x'], $this->terms());
    }

    public function test_cards_i_removed_are_gone(): void
    {
        $this->save($this->owner, [$this->card('a', $this->ids[0]), $this->card('new')], $this->seen());
        $this->assertSame(['a', 'new'], $this->terms());
    }

    public function test_saving_again_after_a_lost_answer_adds_nothing_twice(): void
    {
        $cards = [...$this->cards(), $this->card('mine'), $this->card('mine'), $this->card('other')];
        $this->save($this->owner, $cards, $this->seen());
        $ids = $this->set->flashcards()->pluck('id')->all();
        $this->save($this->owner, $cards, $this->seen());

        $this->assertSame(['a', 'b', 'c', 'mine', 'mine', 'other'], $this->terms());
        $this->assertSame($ids, $this->set->flashcards()->pluck('id')->all());
    }

    public function test_a_set_never_ends_up_with_fewer_than_2_cards(): void
    {
        $this->save($this->friend, [$this->card('x'), $this->card('y')], $this->seen());
        Flashcard::where('study_set_id', $this->set->id)->delete();
        $this->save($this->owner, $this->cards(), $this->seen());

        $this->assertSame(['a', 'b', 'c'], $this->terms());

        Flashcard::where('study_set_id', $this->set->id)->delete();
        Flashcard::create(['study_set_id' => $this->set->id, 'term' => 'x', 'definition' => 'x', 'position' => 0]);
        $this->save($this->owner, $this->cards(), $this->seen());

        $this->assertSame(['a', 'b', 'c', 'x'], $this->terms());
    }

    public function test_old_apps_save_as_before(): void
    {
        $this->save($this->friend, [...$this->cards(), $this->card('friend')]);
        $this->save($this->owner, $this->cards());

        $this->assertSame(['a', 'b', 'c'], $this->terms());
    }
}
