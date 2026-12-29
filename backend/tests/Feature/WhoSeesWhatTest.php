<?php

namespace Tests\Feature;

use App\Models\Flashcard;
use App\Models\FlashcardBookmark;
use App\Models\FlashcardProgress;
use App\Models\MatchScore;
use App\Models\Post;
use App\Models\PostLike;
use App\Models\SpeedRoundScore;
use App\Models\StudyClass;
use App\Models\StudySession;
use App\Models\StudySet;
use App\Models\StudySetBookmark;
use App\Models\Topic;
use App\Models\User;
use App\Models\UserBlock;
use App\Models\UserNotification;
use App\Services\LeaderboardNotifier;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Routing\Middleware\ThrottleRequests;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

/**
 * Opens every GET route of the API with every id, as different people, and
 * looks for text that person must never see. New routes are checked too.
 */
class WhoSeesWhatTest extends TestCase
{
    use RefreshDatabase;

    /** @var array<string, User> */
    private array $people = [];
    /** @var array<string, StudySet> */
    private array $sets = [];
    /** @var array<string, Post> */
    private array $posts = [];
    /** @var array<string, StudyClass> */
    private array $classes = [];

    protected function setUp(): void
    {
        parent::setUp();
        $this->mock(LeaderboardNotifier::class)->shouldIgnoreMissing();

        foreach (['viewer', 'author', 'admin', 'blocked', 'blocker', 'teacher', 'stranger'] as $i => $who) {
            $this->people[$who] = User::factory()->create(['name' => "Name {$who}", 'email' => "{$who}@mail.test", 'uid' => "uid-{$who}"]);
            $this->people[$who]->forceFill(['phone' => "61500000{$i}"])->save();
        }
        $this->people['admin']->forceFill(['is_admin' => true])->save();

        foreach ([
            'open' => 'author', 'link' => 'author', 'openedlink' => 'author', 'secret' => 'author', 'binned' => 'author',
            'ofadmin' => 'admin', 'ofblocked' => 'blocked', 'ofblocker' => 'blocker',
            'homework' => 'teacher', 'otherclass' => 'teacher', 'notshared' => 'stranger',
        ] as $tag => $owner) {
            $this->addContent($tag, $this->people[$owner]);
        }

        // Everybody used everything, back when it was still public. (Admins
        // are only hidden in lists, search and profiles, so not here.)
        foreach ($this->people as $who => $user) {
            if ($who !== 'admin') {
                $this->useEverything($user);
            }
        }

        // Now the owners change their minds.
        $change = function (string $tag, array $values) {
            $this->sets[$tag]->forceFill($values)->save();
            $this->posts[$tag]->forceFill($values)->save();
        };
        $change('link', ['visible_to' => 'people_with_link']);
        $change('openedlink', ['visible_to' => 'people_with_link']);
        foreach (['secret', 'homework', 'otherclass', 'notshared'] as $tag) {
            $change($tag, ['visible_to' => 'just_me']);
        }
        $this->sets['binned']->delete();
        $this->posts['binned']->delete();
        foreach ([$this->sets['openedlink'], $this->posts['openedlink']] as $item) {
            $item->rememberLinkAccess($this->people['viewer']->id);
        }

        UserBlock::create(['blocker_id' => $this->people['viewer']->id, 'blocked_id' => $this->people['blocked']->id]);
        UserBlock::create(['blocker_id' => $this->people['blocker']->id, 'blocked_id' => $this->people['viewer']->id]);

        $this->classes['mine'] = $this->addClass('mine', ['viewer', 'stranger'], ['homework', 'notshared']);
        $this->classes['other'] = $this->addClass('other', ['stranger'], ['otherclass']);
    }

    private function addContent(string $tag, User $owner): void
    {
        $this->sets[$tag] = StudySet::create(['user_id' => $owner->id, 'title' => "Set {$tag}-x", 'description' => "About {$tag}-x", 'visible_to' => 'everyone', 'editable_by' => 'everyone']);
        for ($i = 0; $i < 5; $i++) {
            Flashcard::create(['study_set_id' => $this->sets[$tag]->id, 'term' => "Term{$i} {$tag}-x", 'definition' => "Def{$i} {$tag}-x", 'position' => $i]);
        }
        $topic = Topic::firstOrCreate(['slug' => 'biology'], ['name' => 'Biology', 'is_active' => true])->id;
        $this->sets[$tag]->topics()->attach($topic);
        $this->posts[$tag] = Post::create(['user_id' => $owner->id, 'body' => "Post {$tag}-x", 'visible_to' => 'everyone']);
        $this->posts[$tag]->topics()->attach($topic);
    }

    private function useEverything(User $user): void
    {
        foreach (array_diff_key($this->sets, ['ofadmin' => 0]) as $set) {
            StudySetBookmark::create(['user_id' => $user->id, 'study_set_id' => $set->id]);
            MatchScore::create(['user_id' => $user->id, 'study_set_id' => $set->id, 'time_ms' => 9000 + $user->id, 'plays' => 1]);
            foreach ([30, 60] as $seconds) {
                SpeedRoundScore::create(['user_id' => $user->id, 'study_set_id' => $set->id, 'seconds' => $seconds, 'score' => 10, 'correct' => 5, 'best_streak' => 2, 'plays' => 1]);
            }
            StudySession::create(['user_id' => $user->id, 'study_set_id' => $set->id, 'set_owner_id' => $set->user_id, 'mode' => 'flashcards', 'cards_count' => 5, 'duration_seconds' => 60, 'local_date' => now()->toDateString(), 'local_hour' => 10, 'weekday' => 1]);
            foreach ($set->flashcards as $card) {
                FlashcardBookmark::create(['user_id' => $user->id, 'flashcard_id' => $card->id]);
                (new FlashcardProgress)->forceFill(['user_id' => $user->id, 'flashcard_id' => $card->id, 'status' => 'learning', 'times_known' => 0, 'times_missed' => 1, 'last_reviewed_at' => now()->subDays(3), 'due_at' => now()->subDay()])->save();
            }
        }
        foreach ($this->posts as $post) {
            PostLike::create(['user_id' => $user->id, 'post_id' => $post->id]);
            if ($post->user_id !== $user->id) {
                UserNotification::create(['user_id' => $post->user_id, 'actor_id' => $user->id, 'type' => 'post_like', 'post_id' => $post->id]);
            }
        }
    }

    private function addClass(string $tag, array $members, array $sets): StudyClass
    {
        $class = StudyClass::create(['owner_id' => $this->people['teacher']->id, 'name' => "Class {$tag}-x"]);
        foreach ($members as $who) {
            $class->members()->attach($this->people[$who]->id);
        }
        foreach ($sets as $set) {
            $class->sets()->attach($this->sets[$set]->id);
        }

        return $class;
    }

    /** @return array<string, string> url => body */
    private function openEverything(User $as): array
    {
        $ids = [
            'classes'    => array_map(fn ($c) => $c->id, $this->classes),
            'posts'      => array_map(fn ($p) => $p->id, $this->posts),
            'study-sets' => array_map(fn ($s) => $s->id, array_diff_key($this->sets, ['ofadmin' => 0])),
            'users'      => array_map(fn ($u) => $u->id, $this->people),
        ];
        $queries = [
            'api/v1/search' => ['?q=x', '?q=Term1', '?q=Name', '?q=Set', '?q=Post'],
            'api/v1/feed' => ['', '?type=sets', '?type=posts', '?topic=biology'],
            'api/v1/study-sets/{studySet}/speed-round-scores' => ['?seconds=30'],
            'api/v1/study-sets' => ['', '?search=x'],
        ];

        $bodies = [];
        foreach ($this->routes('GET') as $uri) {
            $part = explode('/', $uri)[2];
            $urls = str_contains($uri, '{')
                ? array_map(fn ($id) => preg_replace('/\{\w+\}/', (string) $id, $uri), $ids[$part] ?? [1])
                : [$uri];
            foreach ($urls as $url) {
                foreach ($queries[$uri] ?? [''] as $query) {
                    $response = $this->asAppUser($as)->getJson("/{$url}{$query}");
                    $this->assertLessThan(500, $response->status(), $url.$query);
                    $bodies[$url.$query] = $response->getContent();
                }
            }
        }

        return $bodies;
    }

    /** @return array<string> */
    private function routes(string $method): array
    {
        return collect(Route::getRoutes()->getRoutes())
            ->filter(fn ($route) => str_starts_with($route->uri(), 'api/v1/') && in_array($method, $route->methods()))
            ->map->uri()->values()->all();
    }

    private function leaks(array $bodies, array $never): array
    {
        $found = [];
        foreach ($bodies as $url => $body) {
            foreach ($never as $text) {
                if (str_contains($body, $text)) {
                    $found[] = "{$url}: {$text}";
                }
            }
        }

        return $found;
    }

    private function privateDataOf(array $who): array
    {
        return array_merge(...array_map(fn ($w) => ["{$w}@mail.test", "uid-{$w}", $this->people[$w]->phone], $who));
    }

    public function test_nobody_sees_what_is_not_theirs(): void
    {
        $others = array_diff(array_keys($this->people), ['viewer']);

        // The author first: Home's shared lists are remembered from this visit.
        $this->openEverything($this->people['author']);
        $bodies = $this->openEverything($this->people['viewer']);

        $this->assertStringContainsString('open-x', $bodies['api/v1/search?q=x'], 'the check itself works');
        $this->assertStringContainsString('homework-x', $bodies["api/v1/study-sets/{$this->sets['homework']->id}"]);

        $this->assertSame([], $this->leaks($bodies, [
            ' link-x', 'secret-x', 'binned-x', 'ofadmin-x', 'ofblocked-x', 'ofblocker-x', 'otherclass-x', 'notshared-x',
            'Class other-x', 'Name admin', 'Name blocker',
            $this->sets['link']->share_code, $this->posts['link']->share_code, $this->classes['other']->join_code,
            ...$this->privateDataOf($others),
        ]));

        // Only the block list still shows the one you blocked.
        $this->assertSame(['api/v1/blocks: Name blocked'], $this->leaks($bodies, ['Name blocked']));
    }

    public function test_a_user_with_nothing_shared(): void
    {
        $bodies = $this->openEverything($this->people['stranger']);

        $this->assertSame([], $this->leaks($bodies, [
            ' link-x', 'openedlink-x', 'secret-x', 'binned-x', 'ofadmin-x', 'Name admin',
            ...$this->privateDataOf(array_diff(array_keys($this->people), ['stranger'])),
        ]));
    }

    /** What belongs to other people, as saved now. */
    private function othersData(): array
    {
        $me = $this->people['viewer']->id;
        $rows = fn (string $table, string $owner = 'user_id') => DB::table($table)->where($owner, '!=', $me)->orderBy('id')->get()->map(fn ($r) => (array) $r)->all();

        return [
            'users' => $rows('users', 'id'),
            // The set everybody may edit isn't in here.
            'sets' => array_filter($rows('study_sets'), fn ($s) => ! in_array($s['id'], [$this->sets['open']->id, $this->sets['openedlink']->id, $this->sets['ofadmin']->id])),
            'posts' => $rows('posts'),
            'classes' => $rows('classes', 'owner_id'),
            'members' => $rows('class_members'),
            'class_sets' => $rows('class_sets', 'class_id'),
            'cards' => DB::table('flashcards')->whereIn('study_set_id', [$this->sets['homework']->id, $this->sets['secret']->id, $this->sets['link']->id])->get()->all(),
            ...collect(['study_set_bookmarks', 'flashcard_bookmarks', 'flashcard_progress', 'match_scores', 'speed_round_scores', 'post_likes', 'user_notifications', 'study_sessions', 'device_tokens', 'payments'])
                ->mapWithKeys(fn ($t) => [$t => $rows($t)])->all(),
        ];
    }

    public function test_nobody_changes_what_is_not_theirs(): void
    {
        $this->withoutMiddleware(ThrottleRequests::class);
        $before = $this->othersData();
        $viewer = $this->people['viewer'];

        foreach (['POST', 'PUT', 'DELETE'] as $method) {
            foreach ($this->routes($method) as $uri) {
                // Your own account and login, and blocks (they would close every door).
                if (in_array($uri, ['api/v1/user', 'api/v1/logout', 'api/v1/auth/login', 'api/v1/subscription/subscribe', 'api/v1/users/{id}/block'])) {
                    continue;
                }
                foreach ($this->sets as $tag => $set) {
                    foreach ($this->people as $user) {
                        $id = ['classes' => $this->classes[$tag === 'open' ? 'mine' : 'other']->id, 'posts' => $this->posts[$tag]->id, 'study-sets' => $set->id,
                            'users' => $user->id, 'flashcards' => $set->flashcards[0]->id][explode('/', $uri)[2]] ?? 1;
                        $url = strtr(preg_replace('/\{(id|studySet|ad)\}/', (string) $id, $uri), ['{userId}' => $user->id, '{setId}' => $set->id]);
                        $this->asAppUser($viewer)->json($method, "/{$url}", [
                            'title' => 'hacked', 'name' => 'hacked', 'body' => 'hacked', 'description' => 'hacked',
                            'visible_to' => 'everyone', 'editable_by' => 'everyone', 'user_id' => $user->id, 'owner_id' => $viewer->id,
                            'study_set_id' => $set->id, 'flashcards' => $set->flashcards->map(fn ($c) => ['id' => $c->id, 'term' => 'hacked', 'definition' => 'hacked'])->all(),
                            'results' => [['id' => $set->flashcards[0]->id, 'known' => true]],
                            'code' => $this->classes['other']->join_code.'X', 'ids' => UserNotification::where('user_id', '!=', $viewer->id)->limit(3)->pluck('id')->all(),
                        ]);
                        if (! str_contains($uri, '{userId}')) {
                            break; // the person makes no difference here
                        }
                    }
                }
            }
        }

        $this->assertSame('hacked', $this->sets['open']->fresh()->title, 'the requests really work: everybody may edit this one');

        foreach ($this->othersData() as $what => $rows) {
            // An unlike takes back your own "liked your post".
            if ($what === 'user_notifications') {
                $mine = fn ($r) => $r['actor_id'] !== $viewer->id;
                [$rows, $before[$what]] = [array_filter($rows, $mine), array_filter($before[$what], $mine)];
            }
            $this->assertEquals(array_values($before[$what]), array_values($rows), $what);
        }
    }

    public function test_share_pages_without_login(): void
    {
        $found = [];
        foreach (['s' => $this->sets, 'p' => $this->posts] as $path => $items) {
            foreach ($items as $tag => $item) {
                foreach ([$item->id, $item->share_code] as $key) {
                    $response = $this->get("/{$path}/{$key}");
                    $this->assertLessThan(500, $response->status());
                    if (str_contains($response->getContent(), "{$tag}-x")) {
                        $found[$tag][] = $key === $item->id ? 'id' : 'code';
                    }
                }
            }
        }

        $this->assertSame([], array_intersect_key($found, array_flip(['secret', 'binned', 'ofadmin', 'homework', 'otherclass', 'notshared'])));
        $this->assertSame(['code', 'code'], $found['link']);
        $this->assertSame(['id', 'code', 'id', 'code'], $found['open']);
    }
}
