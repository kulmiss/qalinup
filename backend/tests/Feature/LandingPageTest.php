<?php

namespace Tests\Feature;

use App\Models\Config;
use App\Models\FlashcardProgress;
use App\Services\ReviewScheduler;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** The website's front page: pictures, links and the numbers in its charts. */
class LandingPageTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Config::flushMemo();
    }

    public function test_every_picture_and_font_on_the_page_exists(): void
    {
        preg_match_all('#/(landing/[\w.-]+)#', $this->get('/')->assertOk()->getContent(), $found);
        $files = array_unique($found[1]);

        $this->assertGreaterThanOrEqual(53, count($files)); // 13 screens × 2 themes × 2 sizes + the font
        foreach ($files as $file) {
            $this->assertFileExists(public_path($file));
        }
    }

    public function test_every_link_on_the_page_works(): void
    {
        $html = $this->get('/')->assertOk()->getContent();
        preg_match_all('#<a [^>]*href="([^"]*)"#', $html, $found);

        foreach (array_unique($found[1]) as $href) {
            if (str_starts_with($href, '#')) {
                $this->assertStringContainsString('id="' . substr($href, 1) . '"', $html, $href);
            } elseif ($href === '/' || str_starts_with($href, url('/'))) {
                $this->assertContains($this->get($href)->status(), [200, 302], $href);
            }
        }
    }

    public function test_the_google_play_button_opens_the_store_and_admin_is_not_shown(): void
    {
        $this->get('/')->assertOk()
            ->assertSee('href="' . e(config('app.play_store_url')) . '"', false)
            ->assertSee('Get it on Google Play')
            ->assertDontSee('Coming soon')
            ->assertDontSee('Admin')
            ->assertDontSee('/admin');
    }

    public function test_the_cards_to_try_work_without_waiting_for_anything(): void
    {
        [$hero] = explode('</section>', explode('<section class="hero">', $this->get('/')->assertOk()->getContent())[1]);

        $this->assertStringContainsString('Card 1 of 5', $hero);
        $this->assertStringContainsString('Mitochondria', $hero);
        $this->assertStringContainsString('I knew it', $hero);
        $this->assertStringNotContainsString('<img', $hero); // no picture to wait for: the first screen is there at once
    }

    public function test_the_theme_button_is_at_the_bottom(): void
    {
        [$page, $footer] = explode('<footer', $this->get('/')->assertOk()->getContent());

        $this->assertStringNotContainsString('<button class="theme"', $page);
        $this->assertStringContainsString('id="themeToggle"', $footer);
    }

    /** @return array<string, array{mixed, ?string}> */
    public static function whatsAppNumbers(): array
    {
        return [
            'spaces and plus' => ['+252 61 1234567', '252611234567'],
            'digits'          => ['252611234567', '252611234567'],
            'a number'        => [252611234567, '252611234567'],
            'empty'           => ['', null],
            'not a number'    => ['soon', null],
            'broken'          => [['x'], null],
            'missing'         => [null, null],
        ];
    }

    /** The number is the one the app uses: Nova → Settings → support. */
    #[DataProvider('whatsAppNumbers')]
    public function test_the_whatsapp_button_for_plus(mixed $number, ?string $digits): void
    {
        Config::updateOrCreate(['key' => 'support'], ['value' => json_encode(['whatsapp' => $number])]);
        Config::flushMemo();
        $page = $this->get('/')->assertOk();

        $digits
            ? $page->assertSee("https://wa.me/{$digits}?text=", false)->assertSee('Become a Plus member on WhatsApp')
                ->assertDontSee('WhatsApp: ')->assertDontSee('+252') // only the button, no number to read
            : $page->assertDontSee('wa.me')->assertDontSee('WhatsApp');
    }

    /** The page says 1, 3, 8, 20, 50 days, and 4 rounds in 30 days. */
    public function test_the_review_numbers_are_the_real_ones(): void
    {
        $row = new FlashcardProgress();
        $at = now()->startOfDay();
        $waits = [];
        $studyDays = [1];

        for ($i = 0, $day = 1; $i < 5; $i++) {
            ReviewScheduler::apply($row, true, $at);
            $waits[] = $row->interval_days;
            $day += $row->interval_days;
            $studyDays[] = $day;
            $at = $row->due_at->copy();
        }

        $this->assertSame([1, 3, 8, 20, 50], $waits);
        $this->assertSame([1, 2, 5, 13], array_values(array_filter($studyDays, fn ($d) => $d <= 30)));
        $this->get('/')
            ->assertSee('a card waits 1, 3, 8, 20 and then 50 days')
            ->assertSee('days 1, 2, 5 and 13')
            ->assertSee('80 answers with smart review');
    }
}
