<?php

namespace Tests\Feature;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

/**
 * http visitors are sent to https by public/.htaccess (the ready-made pages
 * never reach PHP). So the real file is tested with a real Apache.
 * No Apache on this computer = skipped. GitHub has one.
 */
class HttpsRedirectTest extends TestCase
{
    private const LIVE = 'ilays.kulmiss.com';

    private static ?string $dir = null;

    private static bool $running = false;

    private static int $http;

    private static int $https;

    public static function setUpBeforeClass(): void
    {
        $modules = '/usr/lib/apache2/modules';
        if (! is_executable('/usr/sbin/apache2') || ! is_file("{$modules}/mod_ssl.so")) {
            return;
        }

        self::$dir = $dir = sys_get_temp_dir() . '/https-' . bin2hex(random_bytes(6));
        mkdir("{$dir}/public/ready", 0755, true);
        mkdir("{$dir}/public/.well-known/acme-challenge", 0755, true);
        copy(dirname(__DIR__, 2) . '/public/.htaccess', "{$dir}/public/.htaccess");
        file_put_contents("{$dir}/public/index.php", 'laravel');
        file_put_contents("{$dir}/public/robots.txt", 'robots');
        file_put_contents("{$dir}/public/ready/home.html", 'ready home');
        file_put_contents("{$dir}/public/ready/faq.html", 'ready faq');
        file_put_contents("{$dir}/public/.well-known/acme-challenge/token", 'ssl check');

        $key = openssl_pkey_new(['private_key_bits' => 2048]);
        $cert = openssl_csr_sign(openssl_csr_new(['commonName' => self::LIVE], $key), null, $key, 1);
        openssl_x509_export_to_file($cert, "{$dir}/cert.pem");
        openssl_pkey_export_to_file($key, "{$dir}/key.pem");

        [self::$http, self::$https] = [self::freePort(), self::freePort()];
        $load = '';
        foreach (['mpm_prefork', 'authz_core', 'dir', 'mime', 'negotiation', 'rewrite', 'ssl'] as $name) {
            $load .= "LoadModule {$name}_module {$modules}/mod_{$name}.so\n";
        }
        $user = function_exists('posix_geteuid') && posix_geteuid() === 0 ? "User www-data\nGroup www-data" : '';
        $http = self::$http;
        $https = self::$https;
        file_put_contents("{$dir}/apache.conf", <<<CONF
            {$load}
            {$user}
            ServerName localhost
            ServerRoot {$dir}
            DefaultRuntimeDir {$dir}
            PidFile {$dir}/apache.pid
            ErrorLog {$dir}/error.log
            TypesConfig /dev/null
            Listen 127.0.0.1:{$http}
            Listen 127.0.0.1:{$https}
            DocumentRoot {$dir}/public
            DirectoryIndex index.php
            <Directory {$dir}/public>
                AllowOverride All
                Require all granted
            </Directory>
            <VirtualHost 127.0.0.1:{$https}>
                DocumentRoot {$dir}/public
                SSLEngine on
                SSLCertificateFile {$dir}/cert.pem
                SSLCertificateKeyFile {$dir}/key.pem
            </VirtualHost>
            CONF);

        // As a service: Apache ends its whole process group when it stops,
        // and in the foreground that would be the test run too.
        $output = self::apache('start');

        for ($try = 0; $try < 100; $try++) {
            if ($socket = @fsockopen('127.0.0.1', $https, $code, $message, 1)) {
                fclose($socket);
                self::$running = true;

                return;
            }
            usleep(50_000);
        }
        $log = $output . @file_get_contents("{$dir}/error.log");
        self::tearDownAfterClass();
        self::fail("Apache didn't start: {$log}");
    }

    public static function tearDownAfterClass(): void
    {
        if (self::$running) {
            self::$running = false;
            self::apache('stop');
            for ($try = 0; $try < 100 && is_file(self::$dir . '/apache.pid'); $try++) {
                usleep(50_000);
            }
        }
        if (self::$dir) {
            $files = new \RecursiveIteratorIterator(
                new \RecursiveDirectoryIterator(self::$dir, \FilesystemIterator::SKIP_DOTS),
                \RecursiveIteratorIterator::CHILD_FIRST,
            );
            foreach ($files as $file) {
                $file->isDir() ? rmdir($file) : unlink($file);
            }
            rmdir(self::$dir);
            self::$dir = null;
        }
    }

    protected function setUp(): void
    {
        if (! self::$running) {
            $this->markTestSkipped('Needs Apache (apache2 with mod_ssl).');
        }
    }

    /** @param 'start'|'stop' $action */
    private static function apache(string $action): string
    {
        exec('/usr/sbin/apache2 -f ' . escapeshellarg(self::$dir . '/apache.conf') . " -k {$action} 2>&1", $output);

        return implode("\n", $output);
    }

    private static function freePort(): int
    {
        $socket = stream_socket_server('tcp://127.0.0.1:0');
        $port = (int) substr(strrchr(stream_socket_get_name($socket, false), ':'), 1);
        fclose($socket);

        return $port;
    }

    /**
     * @param  string[]  $headers
     * @return array{int, string, string} status, Location, body
     */
    private function open(string $path, string $method = 'GET', string $host = self::LIVE, array $headers = [], bool $https = false): array
    {
        $curl = curl_init(($https ? 'https' : 'http') . '://127.0.0.1:' . ($https ? self::$https : self::$http) . $path);
        curl_setopt_array($curl, [
            CURLOPT_PROXY          => '',
            CURLOPT_CUSTOMREQUEST  => $method,
            CURLOPT_NOBODY         => $method === 'HEAD',
            CURLOPT_HTTPHEADER     => ["Host: {$host}", ...$headers],
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT        => 10,
            // Our own one-day certificate, on this computer only.
            CURLOPT_SSL_VERIFYPEER => false,
            CURLOPT_SSL_VERIFYHOST => 0,
        ]);
        $body = curl_exec($curl);
        $this->assertNotFalse($body, curl_error($curl));

        return [
            curl_getinfo($curl, CURLINFO_RESPONSE_CODE),
            (string) curl_getinfo($curl, CURLINFO_REDIRECT_URL),
            $body,
        ];
    }

    /** @return array<string, array{string}> */
    public static function pages(): array
    {
        return [
            'home (ready file)'   => ['/'],
            'faq (ready file)'    => ['/faq'],
            'question mark'       => ['/faq?lang=so&x=1'],
            'admin login'         => ['/admin/login'],
            'share link'          => ['/s/abc123'],
            'signed email link'   => ['/email/unsubscribe/5?name=a%2Bb%20c%26d&signature=0af'],
            'a normal file'       => ['/robots.txt'],
            'only looks like api' => ['/apis'],
            'api after the ?'     => ['/faq?next=/api/v1'],
        ];
    }

    #[DataProvider('pages')]
    public function test_http_pages_go_to_https(string $path): void
    {
        foreach (['GET', 'HEAD'] as $method) {
            [$status, $location] = $this->open($path, $method);
            $this->assertSame([301, 'https://' . self::LIVE . $path], [$status, $location]);
        }
    }

    /** @return array<string, array{string, string, string}> */
    public static function untouched(): array
    {
        return [
            'app reads the api'     => ['GET', '/api/v1/config', 'laravel'],
            'app sends to the api'  => ['POST', '/api/v1/login', 'laravel'],
            'payment callback'      => ['POST', '/api/waafi/webhook', 'laravel'],
            'payment callback ping' => ['GET', '/api/waafi/webhook?x=1', 'laravel'],
            'a sent form'           => ['POST', '/email/unsubscribe/5?signature=0af', 'laravel'],
            'SSL renewal'           => ['GET', '/.well-known/acme-challenge/token', 'ssl check'],
            'app links'             => ['GET', '/.well-known/assetlinks.json', 'laravel'],
        ];
    }

    #[DataProvider('untouched')]
    public function test_these_still_work_on_http(string $method, string $path, string $body): void
    {
        $this->assertSame([200, '', $body], $this->open($path, $method));
    }

    public function test_https_never_loops(): void
    {
        foreach (['/' => 'ready home', '/faq' => 'ready faq', '/admin/login' => 'laravel', '/robots.txt' => 'robots'] as $path => $body) {
            $this->assertSame([200, '', $body], $this->open($path, https: true));
            // https ends at a proxy in front of the server (Cloudflare, a load balancer).
            $this->assertSame([200, '', $body], $this->open($path, headers: ['X-Forwarded-Proto: https']));
        }
    }

    public function test_other_addresses_stay_on_http(): void
    {
        foreach (['localhost', 'qalinup.test', '192.168.1.5', 'ilays.kulmiss.com.evil.test'] as $host) {
            $this->assertSame([200, '', 'ready home'], $this->open('/', host: $host));
        }
    }
}
