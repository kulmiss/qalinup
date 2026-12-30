<?php

namespace Tests\Feature;

use App\Http\Controllers\ShareImageController;
use App\Support\ShareImage;
use Tests\TestCase;

/**
 * A new link in a WhatsApp group: many phones ask for its picture at the same
 * moment. Now and then one got an error, or half a picture.
 */
class ShareImageAtOnceTest extends TestCase
{
    public function test_a_picture_someone_else_just_made_is_not_touched(): void
    {
        if (! ShareImage::supported()) {
            $this->markTestSkipped('No GD here.');
        }
        $dir  = storage_path('app/og');
        $file = "{$dir}/test-at-once-new.jpg";
        $old  = "{$dir}/test-at-once-old.jpg";
        @mkdir($dir, 0777, true);
        @unlink($file);
        file_put_contents($old, 'old');

        try {
            // While this visitor's picture is drawn, another one's is done.
            $draw = function () use ($file) {
                file_put_contents($file, 'first');

                return 'second';
            };
            $serve = new \ReflectionMethod(ShareImageController::class, 'serve');
            $serve->invoke(new ShareImageController, 'test-at-once', $draw, 'new');

            $this->assertSame('first', file_get_contents($file));
            $this->assertFileDoesNotExist($old);
            $this->assertSame([$file], glob("{$dir}/test-at-once*"));
        } finally {
            array_map('unlink', glob("{$dir}/test-at-once*"));
        }
    }
}
