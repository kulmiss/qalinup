<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\AchievementService;
use App\Support\PhotoPrivacy;
use App\Support\ShareImage;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** Uploaded photos are public, so they must not say where they were taken. */
class PhotoPrivacyTest extends TestCase
{
    use RefreshDatabase;

    private const SECRET = 'GPS-2.0469N-45.3182E';

    protected function setUp(): void
    {
        parent::setUp();
        $this->mock(AchievementService::class)->shouldIgnoreMissing();
        Storage::fake('public');
    }

    private static function picture(string $type, bool $progressive = false): string
    {
        $image = imagecreatetruecolor(64, 40);
        for ($i = 0; $i < 400; $i++) {
            imagesetpixel($image, ($i * 7) % 64, ($i * 13) % 40, ($i * 99991) & 0xFFFFFF);
        }
        imageinterlace($image, $progressive);
        ob_start();
        ("image{$type}")($image);

        return (string) ob_get_clean();
    }

    /** An EXIF block with an orientation and the secret text. */
    private static function exif(int $turn): string
    {
        return "II\x2A\0" . pack('V', 8) . pack('v', 1)
            . pack('vvVvv', 0x0112, 3, 1, $turn, 0) . pack('V', 0) . self::SECRET;
    }

    public static function photos(): array
    {
        $jpeg = function (int $turn, bool $progressive = false) {
            $plain = self::picture('jpeg', $progressive);
            $exif  = "Exif\0\0" . self::exif($turn);
            $extra = "\xFF\xE1" . pack('n', strlen($exif) + 2) . $exif
                . "\xFF\xED" . pack('n', strlen(self::SECRET) + 2) . self::SECRET
                . "\xFF\xFE" . pack('n', strlen(self::SECRET) + 2) . self::SECRET;

            // Notes first, and more notes after the end of the picture.
            return "\xFF\xD8" . $extra . substr($plain, 2) . self::SECRET;
        };

        $plain = self::picture('png');
        $chunk = fn (string $type, string $data) => pack('N', strlen($data)) . $type . $data . pack('N', crc32($type . $data));
        $png   = substr($plain, 0, 33) . $chunk('eXIf', self::exif(1)) . $chunk('tEXt', "Place\0" . self::SECRET) . substr($plain, 33);

        $plain = self::picture('webp');
        $notes = self::exif(1);
        $parts = 'VP8X' . pack('V', 10) . "\x0C\0\0\0" . substr(pack('V', 63), 0, 3) . substr(pack('V', 39), 0, 3)
            . substr($plain, 12) . 'EXIF' . pack('V', strlen($notes)) . $notes . (strlen($notes) % 2 ? "\0" : '');
        $webp  = 'RIFF' . pack('V', strlen($parts) + 4) . 'WEBP' . $parts;

        return [
            'jpeg'                      => ['photo.jpg', $jpeg(1), 1],
            'jpeg, sideways'            => ['photo.jpg', $jpeg(6), 6],
            'progressive jpeg'          => ['photo.jpg', $jpeg(8, true), 8],
            'png'                       => ['photo.png', $png, 1],
            'webp'                      => ['photo.webp', $webp, 1],
        ];
    }

    #[DataProvider('photos')]
    public function test_notes_go_and_the_picture_stays_the_same(string $name, string $photo, int $turn): void
    {
        $this->assertStringContainsString(self::SECRET, $photo);
        $clean = PhotoPrivacy::clean($photo);
        $this->assertStringNotContainsString(self::SECRET, $clean);

        // Every pixel is the same.
        $pixels = function (string $data) {
            $image = imagecreatefromstring($data);
            $all = '';
            for ($y = 0; $y < imagesy($image); $y++) {
                for ($x = 0; $x < imagesx($image); $x++) {
                    $all .= imagecolorat($image, $x, $y) . ',';
                }
            }

            return $all;
        };
        $this->assertSame($pixels($photo), $pixels($clean));

        if (str_ends_with($name, '.jpg')) {
            $exif = @exif_read_data('data://image/jpeg;base64,' . base64_encode($clean));
            $this->assertSame($turn, $exif['Orientation'] ?? 1);
        }

        // Nothing left to remove the second time.
        $this->assertSame($clean, PhotoPrivacy::clean($clean));
    }

    public function test_damaged_files_are_left_alone(): void
    {
        $photo = self::photos()['jpeg'][1];
        $this->assertSame('', PhotoPrivacy::clean(''));
        $this->assertSame('not a photo', PhotoPrivacy::clean('not a photo'));
        foreach (self::photos() as [, $photo]) {
            foreach ([3, 9, 20, 60, 200] as $length) {
                $cut = substr($photo, 0, $length);
                $this->assertSame($cut, PhotoPrivacy::clean($cut));
            }
        }
    }

    #[DataProvider('photos')]
    public function test_post_photos_are_cleaned_on_upload(string $name, string $photo): void
    {
        $user = User::factory()->create();
        $this->asAppUser($user)->post('/api/v1/posts', [
            'body' => 'Hello', 'images' => [UploadedFile::fake()->createWithContent($name, $photo)],
        ])->assertCreated();

        $files = Storage::disk('public')->allFiles('posts');
        $this->assertCount(1, $files);
        $this->assertStringNotContainsString(self::SECRET, Storage::disk('public')->get($files[0]));
    }

    public function test_card_pictures_are_cleaned_on_upload(): void
    {
        $user = User::factory()->create();
        $user->forceFill(['premium_until' => now()->addMonth()])->save();
        [$name, $photo] = self::photos()['jpeg'];

        $path = $this->asAppUser($user)->post('/api/v1/flashcards/images', [
            'image' => UploadedFile::fake()->createWithContent($name, $photo),
        ])->assertCreated()->json('data.path');

        $this->assertStringNotContainsString(self::SECRET, Storage::disk('public')->get($path));
    }

    public function test_old_photos_can_be_cleaned(): void
    {
        [, $photo] = self::photos()['jpeg, sideways'];
        Storage::disk('public')->put('posts/old.jpg', $photo);
        Storage::disk('public')->put('flashcards/1/old.jpg', $photo);
        Storage::disk('public')->put('posts/fine.png', self::picture('png'));

        $this->artisan('photos:clean --dry-run')->expectsOutput('Would clean 2 of 3 photos.')->assertSuccessful();
        $this->assertSame($photo, Storage::disk('public')->get('posts/old.jpg'));

        $this->artisan('photos:clean')->expectsOutput('Cleaned 2 of 3 photos.')->assertSuccessful();
        $this->assertStringNotContainsString(self::SECRET, Storage::disk('public')->get('posts/old.jpg'));
        $this->artisan('photos:clean')->expectsOutput('Cleaned 0 of 3 photos.')->assertSuccessful();
    }

    public function test_a_share_preview_never_opens_a_gigantic_picture(): void
    {
        $load = fn (string $data) => (function () use ($data) {
            $file = tempnam(sys_get_temp_dir(), 'big');
            file_put_contents($file, $data);
            try {
                return $this->load($file);
            } finally {
                unlink($file);
            }
        })->call(new ShareImage('Test'));

        // 5000 x 5000 in one colour: a file of a few KB, 100 MB when opened.
        $big = imagecreate(5000, 5000);
        imagecolorallocate($big, 255, 255, 255);
        ob_start();
        imagepng($big);

        $this->assertNull($load((string) ob_get_clean()));
        $this->assertNotNull($load(self::picture('png')));
    }
}
