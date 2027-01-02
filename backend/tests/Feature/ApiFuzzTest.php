<?php

namespace Tests\Feature;

use App\Models\Flashcard;
use App\Models\Payment;
use App\Models\Plan;
use App\Models\Post;
use App\Models\SponsoredAd;
use App\Models\StudyClass;
use App\Models\StudySet;
use App\Models\Topic;
use App\Models\User;
use App\Services\EmailService;
use App\Services\LeaderboardNotifier;
use App\Services\PushService;
use App\Services\WaafiService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Log\Events\MessageLogged;
use Illuminate\Routing\Middleware\ThrottleRequests;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Route;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

/**
 * Sends broken input to EVERY app API route and fails on any 500.
 * Wrong types, empty, huge, emoji / right-to-left text, deep nesting,
 * bad ids. A 4xx answer is fine; a server crash is a bug.
 */
class ApiFuzzTest extends TestCase
{
    use RefreshDatabase;

    /** Every field name the app's API reads (body and query). */
    private const FIELDS = [
        'title', 'description', 'flashcards', 'body', 'images', 'topics', 'topics_sent', 'visible_to',
        'editable_by', 'keep_image_ids', 'keep_images_sent', 'name', 'phone', 'style', 'seed', 'token',
        'platform', 'device_uid', 'meta', 'note', 'report', 'type', 'id', 'reason', 'details', 'results',
        'study_set_id', 'mode', 'seconds', 'score', 'correct', 'wrong', 'best_streak', 'run', 'time_ms',
        'plan_id', 'async', 'id_token', 'email', 'uid', 'photo', 'level', 'goal', 'country', 'q', 'limit',
        'before', 'per_page', 'page', 'sort', 'unread', 'image', 'fcm_token', 'search', 'topic',
        'duration_seconds', 'cards_studied', 'studied_on', 'app_version', 'build_number', 'locale',
        'timezone', 'utc_offset', 'sdk_int', 'is_physical', 'event', 'payment', 'interests', 'lang',
        'answered_at', 'client_id', 'studied_at', 'cards_count', 'local_date', 'local_hour',
        'cards', 'today', 'file', 'language', 'max_cards', 'code',
    ];

    private array $failures = [];

    private ?string $lastError = null;

    public function test_no_api_route_crashes_on_bad_input(): void
    {
        [$me, $ids] = $this->seedData();

        $this->withoutMiddleware(ThrottleRequests::class);
        foreach ([PushService::class, EmailService::class, LeaderboardNotifier::class] as $service) {
            $this->mock($service)->shouldIgnoreMissing();
        }
        $this->mock(WaafiService::class, fn ($m) => $m->shouldReceive('pay')->andReturn([
            'success' => false, 'pending' => false, 'transaction_id' => null, 'message' => 'Declined', 'code' => 'x',
        ]));
        // AI cards on, but the real AI is never called.
        config(['services.anthropic.key' => 'test-key']);
        Http::preventStrayRequests();
        Event::listen(MessageLogged::class, function (MessageLogged $e) {
            if (in_array($e->level, ['error', 'critical', 'emergency'], true)) {
                $this->lastError = $e->message;
            }
        });

        $requests = 0;
        foreach ($this->routes() as [$method, $uri]) {
            foreach ($this->urlsFor($uri, $ids) as $url) {
                foreach ($this->payloads() as $label => $payload) {
                    Sanctum::actingAs($me);
                    $this->lastError = null;

                    $response = $method === 'GET'
                        ? $this->withHeaders($this->appHeaders())->getJson($url . '?' . http_build_query($payload))
                        : $this->withHeaders($this->appHeaders())->json($method, $url, $payload);
                    $requests++;

                    if ($response->getStatusCode() >= 500) {
                        $why = $this->lastError ?? ($response->json('message') ?? '');
                        $this->failures["{$method} {$uri}"][] = "[{$label}] {$url} -> {$response->getStatusCode()} " . mb_substr((string) $why, 0, 160);
                    }
                }
            }
        }

        // Round 2: valid data with ONE field broken, so the request gets
        // past validation and reaches the code behind it.
        foreach ($this->routes() as [$method, $uri]) {
            $url = $this->urlsFor($uri, $ids)[0];
            foreach ($this->fieldsReadBy($method, $uri, $ids) as $field) {
                foreach (['array' => ['x' => ['y']], 'huge' => str_repeat('Z', 70000), 'null' => null] as $kind => $bad) {
                    $payload = $this->validPayload($ids);
                    data_set($payload, $field, $bad);
                    Sanctum::actingAs($me);
                    $this->lastError = null;

                    $response = $method === 'GET'
                        ? $this->withHeaders($this->appHeaders())->getJson($url . '?' . http_build_query($payload))
                        : $this->withHeaders($this->appHeaders())->json($method, $url, $payload);
                    $requests++;

                    if ($response->getStatusCode() >= 500) {
                        $why = $this->lastError ?? ($response->json('message') ?? '');
                        $this->failures["{$method} {$uri}"][] = "[{$field}={$kind}] {$url} -> {$response->getStatusCode()} " . mb_substr((string) $why, 0, 160);
                    }
                }
            }
        }

        // Last: delete the account (with everything it made above).
        Sanctum::actingAs($me);
        $delete = $this->withHeaders($this->appHeaders())->deleteJson('/api/v1/user');
        if ($delete->getStatusCode() >= 500) {
            $this->failures['DELETE api/v1/user'][] = "-> {$delete->getStatusCode()} " . ($this->lastError ?? '');
        }
        $this->assertDatabaseMissing('users', ['id' => $me->id]);

        $report = collect($this->failures)
            ->map(fn ($lines, $route) => $route . "\n    " . implode("\n    ", array_slice(array_unique($lines), 0, 3)))
            ->implode("\n");

        $this->assertGreaterThan(500, $requests, 'the fuzz must really run');
        $this->assertTrue($this->failures === [], count($this->failures) . " routes crashed (500):\n" . $report);
    }

    /** App API routes (deleting your own account runs separately, last). */
    private function routes(): array
    {
        $routes = [];
        foreach (Route::getRoutes() as $route) {
            $uri = $route->uri();
            if (! str_starts_with($uri, 'api/')) {
                continue;
            }
            foreach (array_diff($route->methods(), ['HEAD']) as $method) {
                $routes[] = [$method, $uri];
            }
        }

        // Deleting your own account is tested once, at the very end.
        return array_values(array_filter($routes, fn ($r) => $r !== ['DELETE', 'api/v1/user']));
    }

    /** The route with real ids, someone else's ids, and junk ids. */
    private function urlsFor(string $uri, array $ids): array
    {
        if (! str_contains($uri, '{')) {
            return ['/' . $uri];
        }

        $values = [
            'id'        => [$ids['mySet'], $ids['otherSet'], $ids['post'], $ids['card'], $ids['shareCode']],
            'studySet'  => [$ids['otherSet'], $ids['privateSet']],
            'ad'        => [$ids['ad']],
            'reference' => ['latest', $ids['reference']],
        ];
        if (str_contains($uri, '/classes/')) {
            $values['id'] = [$ids['class'], $ids['joinedClass']];
        }
        $junk = ['abc', '-1', '0', '999999999', '99999999999999999999999', "1' OR '1'='1", '%F0%9F%98%80'];

        $urls = [];
        preg_match('/\{(\w+)\}/', $uri, $m);
        foreach (array_merge($values[$m[1]] ?? [], $junk) as $value) {
            $urls[] = '/' . preg_replace('/\{\w+\}/', (string) $value, $uri);
        }

        return $urls;
    }

    /** Every field set to the same kind of bad value. */
    private function payloads(): array
    {
        $all = fn ($value) => array_fill_keys(self::FIELDS, $value);

        return [
            'empty'   => [],
            'arrays'  => $all(['x' => ['y' => 'z']]),
            'lists'   => $all([1, 'a', null]),
            'ints'    => $all(-1),
            'bigint'  => $all(PHP_INT_MAX),
            'floats'  => $all(1.5),
            'bools'   => $all(true),
            'nulls'   => $all(null),
            'emoji'   => $all('😀🎉 مرحبا 👩‍👩‍👧 '),
            'huge'    => $all(str_repeat('A', 20000)),
            'sql'     => $all("' OR 1=1; DROP TABLE users; --"),
            'deep'    => $all(json_decode(str_repeat('[', 60) . str_repeat(']', 60), true)),
            'dates'   => $all('2026-02-30T25:61:00Z|abc|def'),
            'cardsok' => ['title' => 'T', 'visible_to' => 'everyone', 'editable_by' => 'just_me',
                'flashcards' => [['term' => ['x'], 'definition' => ['y']], ['term' => 'a', 'definition' => 'b', 'id' => 'zz']],
                'results' => [['id' => 'x', 'known' => 'maybe'], ['id' => ['a']]],
                'report' => ['logs' => ['not', 'text'], 'device' => ['app_version' => ['x']]],
                'meta' => ['a' => ['b' => ['c' => ['d' => ['e' => 'f']]]]]],
        ];
    }

    /**
     * The payload fields this route's controller (or middleware) mentions,
     * plus nested ones like report.logs, so round 2 only breaks what's read.
     */
    private function fieldsReadBy(string $method, string $uri, array $ids): array
    {
        $route = collect(Route::getRoutes())->first(fn ($r) => $r->uri() === $uri && in_array($method, $r->methods(), true));
        $class = $route ? explode('@', $route->getActionName())[0] : null;
        $source = $class && class_exists($class) ? file_get_contents((new \ReflectionClass($class))->getFileName()) : '';

        $fields = [];
        foreach ($this->validPayload($ids) as $field => $value) {
            if (str_contains($source, "'{$field}") || str_contains($source, "\"{$field}")) {
                $fields[] = $field;
                if (is_array($value) && ! array_is_list($value)) {
                    foreach (array_keys($value) as $child) {
                        $fields[] = "{$field}.{$child}";
                    }
                }
            }
        }

        return array_merge($fields, ['lang']); // the language middleware reads it everywhere
    }

    /** A payload every endpoint would accept (as far as it reads it). */
    private function validPayload(array $ids): array
    {
        return [
            'title' => 'Biology basics', 'description' => 'Cells', 'body' => 'Hello class',
            'flashcards' => [['term' => 'Cell', 'definition' => 'Unit of life'], ['term' => 'DNA', 'definition' => 'Genes']],
            'topics' => ['biology'], 'topics_sent' => 1, 'visible_to' => 'everyone', 'editable_by' => 'just_me',
            'keep_image_ids' => [], 'keep_images_sent' => 1, 'name' => 'Amina Ali', 'phone' => '615123456',
            'style' => 'adventurer', 'seed' => 'abc', 'token' => 'push-token-1', 'platform' => 'android',
            'device_uid' => 'dev-1', 'meta' => ['ram' => ['total' => 4]], 'note' => 'The app is slow on login',
            'report' => ['logs' => 'line 1', 'device' => ['app_version' => '3.67.0', 'platform' => 'android', 'model' => 'A10']],
            'type' => 'set', 'id' => $ids['otherSet'], 'reason' => 'spam', 'details' => 'Bad content',
            'results' => [['id' => $ids['card'], 'known' => true]], 'study_set_id' => $ids['otherSet'],
            'mode' => 'match', 'seconds' => 30, 'score' => 100, 'correct' => 5, 'wrong' => 1, 'best_streak' => 3,
            'run' => 'abc', 'time_ms' => 20000, 'plan_id' => $ids['plan'], 'async' => 1, 'level' => 'secondary',
            'goal' => 'exams', 'country' => 'SO', 'interests' => ['biology'], 'q' => 'bio', 'limit' => 10,
            'before' => now()->toIso8601String(), 'per_page' => 10, 'page' => 1, 'sort' => 'newest', 'unread' => 1,
            'search' => 'bio', 'topic' => 'biology', 'duration_seconds' => 60, 'cards_studied' => 5,
            'studied_on' => now()->toDateString(), 'app_version' => '3.67.0', 'build_number' => '367',
            'locale' => 'en', 'timezone' => 'Africa/Mogadishu', 'utc_offset' => 180, 'sdk_int' => 33,
            'is_physical' => true, 'lang' => 'so', 'answered_at' => now()->subHour()->toIso8601String(),
            'client_id' => '3f0c9a52-6f0e-4b35-9f5e-0d6c4a1b2c3d', 'studied_at' => now()->subHour()->toIso8601String(),
            'language' => 'so', 'max_cards' => 10, 'code' => $ids['classCode'],
            'cards' => 20, 'today' => now()->toDateString(),
            'cards_count' => 5, 'local_date' => now()->toDateString(), 'local_hour' => 12,
        ];
    }

    private function seedData(): array
    {
        $me    = User::factory()->create();
        $other = User::factory()->create();

        $mySet      = StudySet::create(['user_id' => $me->id, 'title' => 'Mine', 'visible_to' => 'everyone']);
        $otherSet   = StudySet::create(['user_id' => $other->id, 'title' => 'Theirs', 'visible_to' => 'everyone']);
        $privateSet = StudySet::create(['user_id' => $other->id, 'title' => 'Private', 'visible_to' => 'just_me']);
        foreach ([$mySet, $otherSet, $privateSet] as $set) {
            foreach (['a', 'b', 'c'] as $i => $term) {
                Flashcard::create(['study_set_id' => $set->id, 'term' => $term, 'definition' => "def {$term}", 'position' => $i]);
            }
        }

        $post = Post::create(['user_id' => $other->id, 'body' => 'Hello', 'visible_to' => 'everyone']);
        Topic::firstOrCreate(['slug' => 'fuzz-topic'], ['name' => 'Fuzz', 'is_active' => true]);
        $ad = SponsoredAd::create(['advertiser' => 'A', 'title' => 'Ad', 'url' => 'https://example.com', 'active' => true]);
        $plan = Plan::create(['name' => 'Monthly', 'price' => 2, 'days' => 30, 'is_active' => true]);
        $payment = Payment::create(['user_id' => $me->id, 'plan_id' => $plan->id, 'phone' => '615000000',
            'amount' => 2, 'status' => 'failed', 'reference_id' => 'REF-FUZZ']);

        $class = StudyClass::create(['owner_id' => $me->id, 'name' => 'My class']);
        $joined = StudyClass::create(['owner_id' => $other->id, 'name' => 'Their class']);
        $joined->members()->attach($me->id);
        $class->sets()->attach($mySet->id);

        return [$me, [
            'class' => $class->id, 'joinedClass' => $joined->id, 'classCode' => $joined->join_code,
            'mySet' => $mySet->id, 'otherSet' => $otherSet->id, 'privateSet' => $privateSet->id,
            'post' => $post->id, 'card' => Flashcard::first()->id, 'shareCode' => $otherSet->share_code,
            'ad' => $ad->id, 'reference' => $payment->reference_id, 'plan' => $plan->id,
        ]];
    }
}
