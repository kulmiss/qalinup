<?php

namespace Tests\Feature;

use App\Models\Config;
use App\Models\User;
use App\Support\ReadyPages;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\URL;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** The website's pages are saved as files, so they open without PHP. */
class ReadyPagesTest extends TestCase
{
    use RefreshDatabase;

    private string $dir;

    protected function setUp(): void
    {
        parent::setUp();
        $this->dir = sys_get_temp_dir() . '/ready-' . bin2hex(random_bytes(6));
        File::makeDirectory($this->dir);
        config(['app.ready_pages' => true, 'app.ready_pages_dir' => $this->dir, 'app.url' => 'https://qalinup.test']);
        URL::useOrigin('https://qalinup.test');
        Config::flushMemo();
    }

    protected function tearDown(): void
    {
        File::deleteDirectory($this->dir);
        parent::tearDown();
    }

    /** @return string[] */
    private function saved(): array
    {
        return array_map('basename', glob($this->dir . '/*'));
    }

    public function test_every_page_is_saved_exactly_as_it_was_sent(): void
    {
        foreach (ReadyPages::PAGES as $path => $name) {
            $html = $this->get('https://qalinup.test/' . ltrim($path, '/'))->assertOk()->getContent();
            $this->assertStringEqualsFile("{$this->dir}/{$name}.html", $html);
        }
        $this->assertCount(count(ReadyPages::PAGES), $this->saved()); // and no half-written files
    }

    /** @return array<string, array{string, array<string, string>}> */
    public static function notSaved(): array
    {
        return [
            'another language' => ['https://qalinup.test/faq?lang=so', []],
            'the app'          => ['https://qalinup.test/faq', ['X-App-Locale' => 'so']],
            'any question mark' => ['https://qalinup.test/?utm_source=x', []],
            'a faked address'  => ['https://evil.test/', []],
            'http'             => ['http://qalinup.test/', []],
            'a missing page'   => ['https://qalinup.test/nope', []],
            'a shared link'    => ['https://qalinup.test/c/BIO2A47', []],
        ];
    }

    /** @param array<string, string> $headers */
    #[DataProvider('notSaved')]
    public function test_other_requests_are_never_saved(string $url, array $headers): void
    {
        $this->get($url, $headers);
        $this->assertSame([], $this->saved());
    }

    public function test_nothing_is_saved_when_switched_off(): void
    {
        config(['app.ready_pages' => false]);
        $this->get('https://qalinup.test/')->assertOk();
        $this->assertSame([], $this->saved());
    }

    public function test_a_saved_setting_or_a_deploy_makes_the_pages_new_again(): void
    {
        $this->get('https://qalinup.test/')->assertOk();
        $this->assertSame(['home.html'], $this->saved());
        Config::updateOrCreate(['key' => 'support'], ['value' => '{"whatsapp":"252611234567"}']);
        $this->assertSame([], $this->saved());

        $this->get('https://qalinup.test/')->assertSee('wa.me/252611234567');
        $this->assertSame(['home.html'], $this->saved());
        $this->artisan('pages:clear')->assertSuccessful();
        $this->assertSame([], $this->saved());
    }

    public function test_public_pages_set_no_cookies(): void
    {
        foreach (['/', '/faq', '/open', '/c/BIO2A47'] as $path) {
            $this->assertSame([], $this->get($path)->assertOk()->headers->getCookies(), $path);
        }
    }

    /** The web server's rule and headers must say the same as the PHP side. */
    public function test_the_web_server_files_match(): void
    {
        $pages = array_diff(array_values(ReadyPages::PAGES), ['home']);
        $this->assertStringContainsString(
            'RewriteRule ^(' . implode('|', $pages) . ')$ ready/$1.html [L]',
            file_get_contents(public_path('.htaccess')),
        );

        preg_match_all('/Header set (\S+) "([^"]*)"/', file_get_contents(public_path('ready/.htaccess')), $found);
        $file = array_combine($found[1], $found[2]);
        $page = $this->get('https://qalinup.test/')->headers;
        foreach (['X-Content-Type-Options', 'X-Frame-Options', 'Referrer-Policy', 'Permissions-Policy', 'Strict-Transport-Security', 'Vary'] as $name) {
            $this->assertSame($page->get($name), $file[$name], $name);
        }
        $this->assertEqualsCanonicalizing(explode(', ', $page->get('Cache-Control')), explode(', ', $file['Cache-Control']));
    }

    public function test_a_missing_page_has_the_website_design_and_a_way_back(): void
    {
        $this->get('/nope')->assertNotFound()->assertSee('href="/"', false)->assertSee('Get it on Google Play');
    }

    public function test_special_letters_in_a_title_are_escaped_once(): void
    {
        Config::updateOrCreate(['key' => 'app_name'], ['value' => 'Q&A <b>']);
        Config::flushMemo();
        foreach (['/', '/faq', '/open', '/c/BIO2A47'] as $path) {
            $html = $this->get($path)->assertOk()->getContent();
            preg_match('#<title>(.*?)</title>#', $html, $title);
            $this->assertStringContainsString('Q&amp;A &lt;b&gt;', $title[1], $path);
        }
    }

    public function test_the_unsubscribe_page_has_the_website_design(): void
    {
        URL::forceRootUrl(null);
        $user = User::factory()->create();
        $this->get(URL::signedRoute('email.unsubscribe', ['user' => $user->id]))->assertOk()->assertSee('id="themeToggle"', false);
    }
}
