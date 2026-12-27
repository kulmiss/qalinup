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

        $this->assertGreaterThanOrEqual(15, count($files)); // 7 screens × 2 themes + the font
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

    /** @return array<string, array{?string, bool}> */
    public static function storeSettings(): array
    {
        return [
            'not set'  => [null, false],
            'off'      => ['0', false],
            'typo'     => ['soon', false],
            'released' => ['1', true],
        ];
    }

    #[DataProvider('storeSettings')]
    public function test_the_google_play_button_is_a_link_only_after_the_release(?string $value, bool $link): void
    {
        if ($value !== null) {
            Config::updateOrCreate(['key' => 'play_store_live'], ['value' => $value]);
        }
        Config::flushMemo();
        $page = $this->get('/')->assertOk();

        if ($link) {
            $page->assertSee('href="' . e(config('app.play_store_url')) . '"', false)->assertDontSee('Coming soon');
        } else {
            $page->assertSee('Coming soon on Google Play')->assertDontSee(config('app.play_store_url'));
        }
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
