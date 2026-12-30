<?php

namespace Tests\Feature;

use App\Models\AiRequest;
use App\Models\Config;
use App\Models\StudySet;
use App\Models\User;
use App\Support\PdfPages;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Routing\Middleware\ThrottleRequests;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/** Make cards from a photo or PDF. The real AI is never called here. */
class AiCardsTest extends TestCase
{
    use RefreshDatabase;

    private const URL = '/api/v1/ai/cards';

    protected function setUp(): void
    {
        parent::setUp();
        config(['services.anthropic.key' => 'test-key', 'services.anthropic.model' => 'claude-haiku-5-5']);
        Http::preventStrayRequests();
    }

    // ------------------------------------------------------------ helpers

    /** What the AI answers: a list of cards. */
    private function answer(mixed $cards, string $stop = 'tool_use'): array
    {
        return [
            'id' => 'msg_1', 'type' => 'message', 'role' => 'assistant', 'model' => 'claude-haiku-5-5',
            'content'     => [['type' => 'tool_use', 'id' => 'toolu_1', 'name' => 'save_flashcards', 'input' => ['cards' => $cards]]],
            'stop_reason' => $stop,
            'usage'       => ['input_tokens' => 1500, 'output_tokens' => 200],
        ];
    }

    private function aiSays(mixed $cards = [['term' => 'Cell', 'definition' => 'Unit of life']], string $stop = 'tool_use'): void
    {
        Http::fake(['api.anthropic.com/*' => Http::response($this->answer($cards, $stop))]);
    }

    private function photo(int $w = 400, int $h = 300): UploadedFile
    {
        return UploadedFile::fake()->image('notes.jpg', $w, $h);
    }

    private function pdf(int $pages = 2, string $name = 'notes.pdf'): UploadedFile
    {
        return UploadedFile::fake()->createWithContent($name, self::pdfBytes($pages));
    }

    private static function pdfBytes(int $pages): string
    {
        $kids = implode(' ', array_map(fn ($i) => ($i + 3) . ' 0 R', range(0, $pages - 1)));
        $pdf = "%PDF-1.4\n1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n"
            . "2 0 obj\n<< /Type /Pages /Kids [{$kids}] /Count {$pages} >>\nendobj\n";
        for ($i = 0; $i < $pages; $i++) {
            $pdf .= ($i + 3) . " 0 obj\n<< /Type /Page /Parent 2 0 R /Resources << >> /MediaBox [0 0 612 792] >>\nendobj\n";
        }

        return $pdf . "trailer\n<< /Root 1 0 R >>\n%%EOF\n";
    }

    private function send(User $user, ?UploadedFile $file, array $fields = []): TestResponse
    {
        return $this->asAppUser($user)->post(self::URL, array_filter(['file' => $file]) + $fields);
    }

    private function setting(string $key, string $value): void
    {
        Config::updateOrCreate(['key' => $key], ['value' => $value]);
    }

    private function used(User $user, int $times, string $status = AiRequest::SUCCESS, $when = null): void
    {
        for ($i = 0; $i < $times; $i++) {
            AiRequest::create(['user_id' => $user->id, 'kind' => 'image', 'status' => $status])
                ->forceFill(['created_at' => $when ?? now()])->save();
        }
    }

    private function plusUser(): User
    {
        return User::factory()->create()->forceFill(['premium_until' => now()->addMonths(3)]);
    }

    // ------------------------------------------------------------- success

    public function test_a_photo_becomes_cards_and_nothing_is_saved(): void
    {
        Storage::fake('public');
        $this->aiSays([['term' => 'Cell', 'definition' => 'Unit of life'], ['term' => 'DNA', 'definition' => 'Genes']]);
        $user = User::factory()->create();

        $this->send($user, $this->photo())
            ->assertOk()
            ->assertJsonPath('data.cards.0', ['term' => 'Cell', 'definition' => 'Unit of life'])
            ->assertJsonCount(2, 'data.cards')
            ->assertJsonPath('data.remaining_this_month', 2)
            ->assertJsonPath('data.limit_per_month', 3);

        Http::assertSentCount(1);
        Http::assertSent(function (Request $r) {
            $block = $r['messages'][0]['content'][0];

            return $r->url() === 'https://api.anthropic.com/v1/messages'
                && $r->hasHeader('x-api-key', 'test-key')
                && $r->hasHeader('anthropic-version', '2023-06-01')
                && $r['model'] === 'claude-haiku-5-5'
                && $r['tool_choice'] === ['type' => 'tool', 'name' => 'save_flashcards']
                && $r['tools'][0]['name'] === 'save_flashcards'
                && ! isset($r['temperature'])
                && $block['type'] === 'image'
                && $block['source']['type'] === 'base64'
                && $block['source']['media_type'] === 'image/jpeg'
                && getimagesizefromstring(base64_decode($block['source']['data']))[0] === 400
                && str_contains($r['messages'][0]['content'][1]['text'], 'at most 30 flashcards');
        });

        $this->assertDatabaseHas('ai_requests', [
            'user_id' => $user->id, 'kind' => 'image', 'pages' => 1, 'status' => 'success',
            'input_tokens' => 1500, 'output_tokens' => 200,
        ]);
        $this->assertSame(0, StudySet::count());
        $this->assertSame([], Storage::disk('public')->allFiles());
    }

    public function test_a_pdf_is_sent_as_a_document_with_its_page_count(): void
    {
        $this->aiSays();
        $user = User::factory()->create();

        $this->send($user, $this->pdf(7), ['language' => 'so', 'max_cards' => 12])->assertOk();

        Http::assertSent(function (Request $r) {
            [$block, $text] = $r['messages'][0]['content'];

            return $block['type'] === 'document'
                && $block['source']['media_type'] === 'application/pdf'
                && base64_decode($block['source']['data']) === self::pdfBytes(7)
                && str_contains($text['text'], 'at most 12 flashcards')
                && str_contains($text['text'], 'Somali');
        });
        $this->assertDatabaseHas('ai_requests', ['kind' => 'pdf', 'pages' => 7, 'status' => 'success']);
    }

    public function test_png_and_webp_work_too(): void
    {
        $this->aiSays();
        $user = $this->plusUser();
        $user->save();

        $this->send($user, UploadedFile::fake()->image('a.png', 50, 50))->assertOk();
        $this->send($user, UploadedFile::fake()->image('a.webp', 50, 50))->assertOk();

        $types = Http::recorded()->map(fn ($pair) => $pair[0]['messages'][0]['content'][0]['source']['media_type'])->all();
        $this->assertSame(['image/png', 'image/webp'], $types);
    }

    public function test_a_very_big_photo_is_made_smaller_before_sending(): void
    {
        $this->aiSays();

        $this->send(User::factory()->create(), $this->photo(4500, 900))->assertOk();

        Http::assertSent(function (Request $r) {
            $source = $r['messages'][0]['content'][0]['source'];
            [$w, $h] = getimagesizefromstring(base64_decode($source['data']));

            return $source['media_type'] === 'image/jpeg' && [$w, $h] === [2000, 400];
        });
    }

    /** Phones save a sideways photo plus a note "turn me" (EXIF). */
    #[\PHPUnit\Framework\Attributes\TestWith([4500, 900, 400, 2000])]
    #[\PHPUnit\Framework\Attributes\TestWith([600, 300, 300, 600])]
    public function test_a_sideways_phone_photo_is_sent_upright(int $w, int $h, int $sentW, int $sentH): void
    {
        $this->aiSays();

        // Left half black. Turned a quarter to the right, that's the top.
        $image = imagecreatetruecolor($w, $h);
        imagefill($image, 0, 0, 0xFFFFFF);
        imagefilledrectangle($image, 0, 0, intdiv($w, 2), $h, 0x000000);
        ob_start();
        imagejpeg($image, null, 90);
        $jpeg = ob_get_clean();
        $tiff = "MM\0*" . pack('N', 8) . pack('n', 1) . pack('nnNnn', 0x0112, 3, 1, 6, 0) . pack('N', 0);
        $exif = "Exif\0\0" . $tiff;
        $jpeg = substr($jpeg, 0, 2) . "\xFF\xE1" . pack('n', strlen($exif) + 2) . $exif . substr($jpeg, 2);

        $this->send(User::factory()->create(), UploadedFile::fake()->createWithContent('notes.jpg', $jpeg))->assertOk();

        Http::assertSent(function (Request $r) use ($sentW, $sentH) {
            $sent = imagecreatefromstring(base64_decode($r['messages'][0]['content'][0]['source']['data']));
            $isDark = fn (int $y) => (imagecolorat($sent, 50, $y) & 0xFF) < 100;

            return [imagesx($sent), imagesy($sent)] === [$sentW, $sentH] && $isDark(20) && ! $isDark($sentH - 20);
        });
    }

    public function test_the_uploaded_temp_file_is_deleted(): void
    {
        $this->aiSays();
        $file = $this->photo();
        $path = $file->getRealPath();

        $this->send(User::factory()->create(), $file)->assertOk();

        $this->assertFileDoesNotExist($path);
    }

    public function test_the_cards_can_be_saved_as_a_normal_set(): void
    {
        $this->aiSays([
            ['term' => str_repeat('é', 400), 'definition' => str_repeat('d', 6000)],
            ['term' => 'B', 'definition' => 'b'],
        ]);
        $user = User::factory()->create();

        $cards = $this->send($user, $this->photo())->assertOk()->json('data.cards');

        $this->asAppUser($user)->postJson('/api/v1/study-sets', [
            'title' => 'From AI', 'visible_to' => 'just_me', 'editable_by' => 'just_me', 'flashcards' => $cards,
        ])->assertSuccessful();
        $this->assertSame(1, StudySet::count());
    }

    // ------------------------------------------------------------ cleaning

    public function test_the_answer_is_cleaned(): void
    {
        $this->aiSays([
            ['term' => '  Cell  ', 'definition' => "\nUnit of life "],
            ['term' => 'cell', 'definition' => 'unit of life'],        // double
            ['term' => 'Cell', 'definition' => 'A small room'],        // same word, other meaning: kept
            ['term' => '', 'definition' => 'x'],
            ['term' => 'x', 'definition' => '   '],
            ['term' => 'no definition'],
            ['term' => ['a'], 'definition' => 'x'],
            'just text', null, 7,
            ['term' => 1914, 'definition' => 'World War I starts'],     // a number is fine
            ['term' => "A\x07B", 'definition' => str_repeat('d', 6000)],
            ['term' => str_repeat('t', 300), 'definition' => 'long'],
        ]);

        $cards = $this->send(User::factory()->create(), $this->photo())->assertOk()->json('data.cards');

        $this->assertSame(['Cell', 'Cell', '1914', 'AB', str_repeat('t', 255)], array_column($cards, 'term'));
        $this->assertSame('Unit of life', $cards[0]['definition']);
        $this->assertSame(5000, mb_strlen($cards[3]['definition']));
    }

    public function test_never_more_cards_than_asked(): void
    {
        $many = array_map(fn ($i) => ['term' => "t{$i}", 'definition' => "d{$i}"], range(1, 80));
        $this->aiSays($many);
        $user = User::factory()->create();

        $this->send($user, $this->photo())->assertJsonCount(30, 'data.cards');
        $this->send($user, $this->photo(), ['max_cards' => 60])->assertJsonCount(60, 'data.cards');
        $this->send($user, $this->photo(), ['max_cards' => 1])->assertJsonCount(1, 'data.cards');
    }

    public function test_an_answer_cut_in_the_middle_loses_its_last_card(): void
    {
        $this->aiSays([['term' => 'A', 'definition' => 'a'], ['term' => 'B', 'definition' => 'half a sen']], 'max_tokens');

        $this->send(User::factory()->create(), $this->photo())
            ->assertOk()->assertJsonCount(1, 'data.cards')->assertJsonPath('data.cards.0.term', 'A');
    }

    // -------------------------------------------------------------- limits

    public function test_free_users_get_three_a_month_then_the_plus_hint(): void
    {
        $this->aiSays();
        $user = User::factory()->create();

        foreach ([2, 1, 0] as $left) {
            $this->send($user, $this->photo())->assertOk()->assertJsonPath('data.remaining_this_month', $left);
        }

        $this->send($user, $this->photo())
            ->assertStatus(429)
            ->assertJsonPath('limit_reached', true)
            ->assertJsonPath('premium_required', true)
            ->assertJsonPath('data.remaining_this_month', 0);
        Http::assertSentCount(3); // the 4th never reached the AI
    }

    public function test_plus_users_get_fifty_and_no_upgrade_hint(): void
    {
        $this->aiSays();
        $user = $this->plusUser();
        $user->save();
        $this->used($user, 49);

        $this->send($user, $this->photo())->assertOk()->assertJsonPath('data.remaining_this_month', 0);
        $this->send($user, $this->photo())
            ->assertStatus(429)
            ->assertJsonPath('limit_reached', true)
            ->assertJsonPath('premium_required', false);
    }

    public function test_the_limit_starts_again_in_a_new_month(): void
    {
        $this->aiSays();
        $user = User::factory()->create();
        $this->travelTo('2027-01-31 23:50:00');
        $this->used($user, 3);
        $this->send($user, $this->photo())->assertStatus(429);

        $this->travelTo('2027-02-01 00:01:00');
        $this->send($user, $this->photo())->assertOk()->assertJsonPath('data.remaining_this_month', 2);
    }

    public function test_the_limits_come_from_nova(): void
    {
        $this->aiSays();
        $user = User::factory()->create();
        $this->setting('ai_cards_free_per_month', '1');

        $this->send($user, $this->photo())->assertOk()->assertJsonPath('data.limit_per_month', 1);
        $this->send($user, $this->photo())->assertStatus(429);

        $this->setting('ai_cards_free_per_month', '-5'); // a typo must not break it
        $this->asAppUser($user)->getJson(self::URL)
            ->assertOk()->assertJsonPath('data.limit_per_month', 0)->assertJsonPath('data.remaining_this_month', 0);
    }

    public function test_other_users_and_failed_tries_do_not_count(): void
    {
        $this->aiSays();
        $me = User::factory()->create();
        $this->used(User::factory()->create(), 3);
        $this->used($me, 5, AiRequest::FAILED);
        $this->used($me, 5, AiRequest::EMPTY);

        $this->asAppUser($me)->getJson(self::URL)
            ->assertOk()
            ->assertJsonPath('data.enabled', true)
            ->assertJsonPath('data.used_this_month', 0)
            ->assertJsonPath('data.remaining_this_month', 3)
            ->assertJsonPath('data.is_premium', false);
        $this->send($me, $this->photo())->assertOk();
    }

    public function test_when_plus_ends_the_free_limit_is_back_without_going_below_zero(): void
    {
        $user = User::factory()->create();
        $this->used($user, 20);

        $this->asAppUser($user)->getJson(self::URL)
            ->assertJsonPath('data.used_this_month', 20)->assertJsonPath('data.remaining_this_month', 0);
    }

    public function test_two_uploads_at_once_cannot_both_use_the_last_one(): void
    {
        $this->aiSays();
        $user = User::factory()->create();
        $lock = Cache::lock("ai-cards:{$user->id}", 120);
        $lock->get();

        $this->send($user, $this->photo())->assertStatus(429)->assertJsonMissingPath('limit_reached');
        Http::assertNothingSent();

        $lock->release();
        $this->send($user, $this->photo())->assertOk();
        $this->send($user, $this->photo())->assertOk(); // released after each one
    }

    /** The answer got lost on slow internet, and the app sends the file again. */
    public function test_the_same_file_sent_again_gives_the_same_cards_and_counts_once(): void
    {
        $this->aiSays();
        $user = User::factory()->create();
        $this->used($user, 2); // this is the last one of the month
        $id = ['client_id' => '0b8f3c1e-5a57-4c55-9a39-2f6d1f0c7e11'];

        $first = $this->send($user, $this->photo(), $id)->assertOk();
        $again = $this->send($user, $this->photo(), $id)->assertOk();

        $this->assertSame($first->json('data'), $again->json('data'));
        $this->assertSame(0, $again->json('data.remaining_this_month'));
        Http::assertSentCount(1);

        // Another file, or somebody else with the same id, is a new one.
        $this->send($user, $this->photo())->assertStatus(429);
        $this->send(User::factory()->create(), $this->photo(), $id)->assertOk();
        Http::assertSentCount(2);
        $this->send($user, $this->photo(), ['client_id' => ['x']])->assertStatus(422);
    }

    public function test_ten_tries_a_minute(): void
    {
        $user = User::factory()->create();
        for ($i = 0; $i < 10; $i++) {
            $this->send($user, null)->assertStatus(422);
        }
        $this->send($user, null)->assertStatus(429);
    }

    // ---------------------------------------------------------- turned off

    public function test_turned_off_in_nova(): void
    {
        $user = User::factory()->create();
        $this->setting('ai_cards_enabled', '0');

        $this->send($user, $this->photo())->assertStatus(403);
        $this->asAppUser($user)->getJson(self::URL)->assertOk()->assertJsonPath('data.enabled', false);
        Http::assertNothingSent();
    }

    public function test_off_until_the_key_is_in_env(): void
    {
        config(['services.anthropic.key' => null]);
        $user = User::factory()->create();

        $this->send($user, $this->photo())->assertStatus(403);
        $this->asAppUser($user)->getJson(self::URL)->assertJsonPath('data.enabled', false);
    }

    public function test_login_needed(): void
    {
        $this->withHeaders($this->appHeaders())->postJson(self::URL)->assertStatus(401);
        $this->withHeaders($this->appHeaders())->getJson(self::URL)->assertStatus(401);
    }

    // ---------------------------------------------------------- wrong files

    public function test_wrong_files_and_fields_are_refused_before_the_ai(): void
    {
        $this->withoutMiddleware(ThrottleRequests::class);
        $user = User::factory()->create();
        $bad = [
            'nothing'      => [null, []],
            'text file'    => [UploadedFile::fake()->createWithContent('a.txt', 'hello'), []],
            'fake jpg'     => [UploadedFile::fake()->createWithContent('a.jpg', '<?php echo 1;'), []],
            'gif'          => [UploadedFile::fake()->image('a.gif'), []],
            'empty'        => [UploadedFile::fake()->createWithContent('a.pdf', ''), []],
            'big photo'    => [$this->photo()->size(8193), []],
            'big pdf'      => [$this->pdf()->size(10241), []],
            'language'     => [$this->photo(), ['language' => 'fr']],
            'language arr' => [$this->photo(), ['language' => ['so']]],
            'max 0'        => [$this->photo(), ['max_cards' => 0]],
            'max 61'       => [$this->photo(), ['max_cards' => 61]],
            'max text'     => [$this->photo(), ['max_cards' => 'many']],
        ];

        foreach ($bad as $name => [$file, $fields]) {
            $response = $this->send($user, $file, $fields);
            $this->assertSame(422, $response->status(), $name);
            $this->assertNotEmpty($response->json('message'), $name);
        }
        $this->asAppUser($user)->post(self::URL, ['file' => [$this->photo(), $this->photo()]])->assertStatus(422);
        $this->asAppUser($user)->post(self::URL, ['file' => 'not a file'])->assertStatus(422);

        Http::assertNothingSent();
        $this->assertSame(0, AiRequest::count());
    }

    public function test_sizes_right_on_the_limit_are_fine(): void
    {
        $this->aiSays();
        $user = User::factory()->create();

        $this->send($user, $this->photo()->size(8192))->assertOk();
        $this->send($user, $this->pdf()->size(10240))->assertOk(); // a PDF may be bigger than a photo
        $this->send($user, $this->pdf(20))->assertOk();
    }

    public function test_too_many_pages_or_an_unreadable_pdf(): void
    {
        $user = User::factory()->create();

        $this->send($user, $this->pdf(21))->assertStatus(422)->assertJsonPath('message', 'The PDF can have at most 20 pages.');
        $this->send($user, UploadedFile::fake()->createWithContent('a.pdf', "%PDF-1.4\nbroken"))->assertStatus(422);
        Http::assertNothingSent();
    }

    public function test_page_counting(): void
    {
        $this->assertSame(1, PdfPages::count(self::pdfBytes(1)));
        $this->assertSame(250, PdfPages::count(self::pdfBytes(250)));
        $this->assertNull(PdfPages::count(''));
        $this->assertNull(PdfPages::count('hello /Type /Page'));

        // Bookmarks have a /Count too; it isn't the number of pages.
        $this->assertSame(2, PdfPages::count(self::pdfBytes(2) . "9 0 obj\n<< /Type /Outlines /Count 90 >>\nendobj\n"));

        // Newer PDFs hide the page objects in a compressed stream.
        $inside = gzcompress('2 0 3 60 << /Type /Pages /Kids [3 0 R 4 0 R 5 0 R] /Count 3 >> '
            . str_repeat('<< /Type /Page /Parent 2 0 R >> ', 3));
        $packed = "%PDF-1.5\n1 0 obj\n<< /Type /ObjStm /N 4 /First 10 /Filter /FlateDecode /Length " . strlen($inside)
            . " >>\nstream\n{$inside}\nendstream\nendobj\n%%EOF";
        $this->assertSame(3, PdfPages::count($packed));

        // Words that look like pages inside a picture don't count.
        $this->assertSame(1, PdfPages::count(self::pdfBytes(1) . "8 0 obj\n<< /Length 20 >>\nstream\n/Type /Page /Type /Page\nendstream\nendobj\n"));
    }

    // ------------------------------------------------------------ AI errors

    public function test_no_text_found_does_not_count(): void
    {
        $user = User::factory()->create();
        $this->aiSays([]);

        $this->send($user, $this->photo())
            ->assertStatus(422)
            ->assertJsonPath('message', "We couldn't find any text to turn into cards.");

        // We still paid for it, so the cost is written down.
        $this->assertDatabaseHas('ai_requests', ['user_id' => $user->id, 'status' => 'empty', 'input_tokens' => 1500]);
        $this->asAppUser($user)->getJson(self::URL)->assertJsonPath('data.remaining_this_month', 3);
    }

    public function test_when_the_ai_is_down(): void
    {
        $this->withoutMiddleware(ThrottleRequests::class);
        $user = User::factory()->create();
        $down = [
            'overloaded' => Http::response(['error' => ['message' => 'Overloaded']], 529),
            'error'      => Http::response('<html>bad gateway</html>', 502),
            'busy'       => Http::response(['error' => ['message' => 'Rate limited']], 429),
            'wrong key'  => Http::response(['error' => ['message' => 'invalid x-api-key']], 401),
            'no credit'  => Http::response(['error' => ['message' => 'Your credit balance is too low']], 400),
        ];

        $sequence = Http::fakeSequence('api.anthropic.com/*');
        foreach ($down as $response) {
            $sequence->pushResponse($response);
        }
        foreach (array_keys($down) as $name) {
            $response = $this->send($user, $this->photo());
            $this->assertSame(503, $response->status(), $name);
            $this->assertTrue($response->json('ai_unavailable'), $name);
            $this->assertStringNotContainsString('credit', $response->getContent());
        }

        $this->assertSame(5, AiRequest::where('status', 'failed')->count());
        $this->asAppUser($user)->getJson(self::URL)->assertJsonPath('data.remaining_this_month', 3);
    }

    public function test_a_timeout_is_a_try_again(): void
    {
        Http::fake(fn () => throw new ConnectionException('cURL error 28: timed out'));
        $user = User::factory()->create();

        $this->send($user, $this->photo())->assertStatus(503)->assertJsonPath('ai_unavailable', true);
        $this->send($user, $this->photo())->assertStatus(503); // not stuck on "still being read"
    }

    public function test_a_file_the_ai_cannot_open(): void
    {
        Http::fake(['*' => Http::response(['error' => ['message' => 'The PDF specified was not valid.']], 400)]);

        $this->send(User::factory()->create(), $this->pdf())->assertStatus(422);
        $this->assertDatabaseHas('ai_requests', ['status' => 'empty', 'input_tokens' => null]);
    }

    public function test_broken_ai_answers_never_crash(): void
    {
        $this->withoutMiddleware(ThrottleRequests::class);
        $user = User::factory()->create();
        $text = ['content' => [['type' => 'text', 'text' => 'Sure! Here are your cards']], 'stop_reason' => 'end_turn'];
        $answers = [
            'not json'       => ['hello', 503],
            'empty object'   => [[], 503],
            'text only'      => [$text, 503],
            'cards is text'  => [$this->answer('nope'), 503],
            'cards missing'  => [['content' => [['type' => 'tool_use', 'name' => 'save_flashcards', 'input' => []]]], 503],
            'content text'   => [['content' => 'x', 'usage' => 'y'], 503],
            'only rubbish'   => [$this->answer([1, null, ['term' => 'x']]), 422],
            'refused'        => [['content' => [], 'stop_reason' => 'refusal', 'usage' => ['input_tokens' => 5, 'output_tokens' => 1]], 422],
            'cut to nothing' => [$this->answer([['term' => 'a', 'definition' => 'b']], 'max_tokens'), 422],
        ];

        $sequence = Http::fakeSequence('api.anthropic.com/*');
        foreach ($answers as [$body]) {
            $sequence->push($body);
        }
        foreach ($answers as $name => [, $status]) {
            $this->assertSame($status, $this->send($user, $this->photo())->status(), $name);
        }
        $this->assertSame(0, AiRequest::where('status', 'success')->count());
    }

    // --------------------------------------------------------------- other

    public function test_messages_in_somali(): void
    {
        $user = User::factory()->create();
        $this->used($user, 3);

        $message = $this->asAppUser($user)->withHeaders(['X-App-Locale' => 'so'])
            ->post(self::URL, ['file' => $this->photo()])->assertStatus(429)->json('message');

        $this->assertStringContainsString('50 bishii', $message);
        $this->assertStringNotContainsString(':', $message);
    }

    public function test_deleting_the_account_deletes_the_rows(): void
    {
        $user = User::factory()->create();
        $this->used($user, 2);

        $this->asAppUser($user)->deleteJson('/api/v1/user')->assertSuccessful();

        $this->assertSame(0, AiRequest::count());
    }
}
