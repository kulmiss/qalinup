<?php

namespace Tests\Feature;

use App\Support\ShareImage;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** Texts on the preview pictures of shared links. */
class ShareImageTextTest extends TestCase
{
    public static function texts(): array
    {
        return [
            'starts with a quote'   => ['“Hello” she said', '“Hello” she said'],
            'ends with a quote'     => ['She said “hello”', 'She said “hello”'],
            'starts with a sign'    => ['∫ x² dx = ⅓x³', '∫ x² dx = ⅓x³'],
            'ends with À'           => ['VOILÀ', 'VOILÀ'],
            'accent apart'          => ["Cafe\u{301}", 'Café'],
            'minus stays'           => ['-5 °C', '-5 °C'],
            'loose ends go'         => [' – Biology: cells. ', 'Biology: cells'],
            'new lines'             => ["One\n\ttwo", 'One two'],
            'emoji'                 => ['🧬 Biology 🔬', 'Biology'],
            'Arabic'                => ['علم الأحياء', 'none'],
            'Amharic'               => ['ሰላም', 'none'],
            'Chinese next to Latin' => ['水 = water', '= water'],
            'only signs'            => ['...', 'none'],
            'nothing'               => [null, 'none'],
        ];
    }

    #[DataProvider('texts')]
    public function test_text_is_made_ready_for_the_picture(?string $in, string $out): void
    {
        $this->assertSame($out, (new ShareImage('QalinUp'))->clean($in, 'none'));
    }

    public function test_a_very_long_topic_does_not_run_over_the_cards(): void
    {
        if (! ShareImage::supported()) {
            $this->markTestSkipped('GD is not installed.');
        }
        $draw = fn (string $topic) => imagecreatefromstring((new ShareImage('QalinUp'))->set([
            'title' => 'Cells', 'topic' => $topic, 'count' => 3, 'term' => 'a', 'definition' => 'b',
        ]));

        // The same spot at the right edge, next to the cards.
        [$r, $g, $b] = array_values(imagecolorsforindex($im = $draw(str_repeat('Topic ', 30)), imagecolorat($im, 1190, 156)));
        $this->assertFalse($r > 200 && $g > 150 && $b < 120, 'The yellow label reaches the right edge.');
    }
}
