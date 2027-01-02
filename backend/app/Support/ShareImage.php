<?php

namespace App\Support;

/**
 * Social preview pictures (1200 x 630) for shared links: sets, posts,
 * profiles and the app itself. Drawn with GD at 2x and scaled down, so
 * edges and text come out smooth. Returns JPEG bytes.
 *
 *   (new ShareImage(Config::appName()))->set([...])
 */
class ShareImage
{
    public const W = 1200;
    public const H = 630;

    /** Drawn this many times bigger, then scaled down (anti-aliasing). */
    private const S = 2;

    /** Biggest photo to open (16 megapixels, about 64 MB of memory). */
    private const MAX_PIXELS = 16_000_000;

    // Brand colours (same as the app).
    private const NAVY   = '0A092D';
    private const NAVY2  = '1E1B5E';
    private const BLUE   = '4255FF';
    private const YELLOW = 'FFCD1F';
    private const MUTED  = 'B6BAD4';
    private const INK    = '282E3E';
    private const GREY   = '586380';

    /** @var \GdImage */
    private $im;

    private string $fontDir;
    private string $logo;

    public function __construct(
        private string $brand,
        ?string $fontDir = null,
        ?string $logo = null,
    ) {
        $this->fontDir = $fontDir ?? resource_path('fonts');
        $this->logo    = $logo ?? resource_path('og/logo-q.png');
    }

    /** GD with FreeType is needed to draw text. */
    public static function supported(): bool
    {
        return function_exists('imagettftext') && function_exists('imagecreatetruecolor');
    }

    // =================================================================
    // The four pictures
    // =================================================================

    /**
     * Flashcard set: title, card count, author, and a little stack of
     * flashcards showing the first card.
     * keys: title, count, author, topic?, term?, definition?
     */
    public function set(array $d): string
    {
        $this->background(self::BLUE);
        $this->header();

        $count = (int) ($d['count'] ?? 0);
        $topic = $this->clean($d['topic'] ?? '');
        $y = $this->pill(72, 150, $topic !== '' ? '#' . $topic : 'FLASHCARD SET', self::YELLOW, self::NAVY);

        $title = $this->clean($d['title'] ?? '', 'Flashcard set');
        $y = $this->title($title, 72, $y + 34, 560);

        $meta = $count . ' ' . ($count === 1 ? 'card' : 'cards');
        $author = $this->clean($d['author'] ?? '');
        if ($author !== '') {
            $meta .= '  ·  by ' . $author;
        }
        $this->text($meta, 26, 72, $y + 56, self::MUTED, 'Inter-SemiBold.otf', 560);

        $this->cta('Study it free  →');

        // Card stack on the right.
        $term = $this->clean($d['term'] ?? '', $title);
        $def  = $this->clean($d['definition'] ?? '', 'Tap to flip');
        $this->flashcardStack(905, 335, $term, $def);

        return $this->jpeg();
    }

    /**
     * Post: author, the text (or the first photo), likes.
     * keys: author, text, photo? (local file), avatar? (local file), likes
     */
    public function post(array $d): string
    {
        $this->background('8B5CF6');
        $this->header();

        $author = $this->clean($d['author'] ?? '', 'Someone');
        $likes  = (int) ($d['likes'] ?? 0);
        $text   = $this->clean($d['text'] ?? '');
        $photo  = $d['photo'] ?? null;

        // Author row.
        $this->avatar($d['avatar'] ?? null, $author, 72, 150, 64);
        $this->text($author, 30, 152, 192, 'FFFFFF', 'Inter-Bold.otf', 470);
        $this->text('shared a post', 22, 152, 224, self::MUTED, 'Inter-SemiBold.otf', 470);

        if ($photo && ($img = $this->load($photo))) {
            // Photo on the right, caption on the left.
            if ($text !== '') {
                $this->paragraph('“' . $text . '”', 34, 72, 300, 540, 4, 'FFFFFF');
            }
            $this->photoCard($img, 900, 330, 470, 420, 4);
        } else {
            // Big quote card on the right.
            $this->quoteCard(890, 330, $text !== '' ? $text : 'See this post', 520, 380);
            $this->paragraph($this->brand . ' is where students share notes, tips and questions.', 28, 72, 300, 520, 3, self::MUTED, 'Inter-SemiBold.otf');
        }

        if ($likes > 0) {
            $this->pill(72, 470, '♥  ' . $likes . ' ' . ($likes === 1 ? 'like' : 'likes'), 'FF5C8A', 'FFFFFF');
        }
        $this->cta('See it in the app  →');

        return $this->jpeg();
    }

    /**
     * Profile: big avatar, name, set and post counts.
     * keys: name, avatar? (local file), sets, posts, premium?
     */
    public function user(array $d): string
    {
        $this->background('18AE79');
        $this->header();

        $name  = $this->clean($d['name'] ?? '', 'Student');
        $sets  = (int) ($d['sets'] ?? 0);
        $posts = (int) ($d['posts'] ?? 0);

        $y = $this->pill(72, 150, !empty($d['premium']) ? '★ PLUS MEMBER' : 'STUDENT PROFILE', self::YELLOW, self::NAVY);
        $y = $this->title($name, 72, $y + 34, 600, [72, 64, 56, 48]);
        $this->text('Study my flashcards with me', 26, 72, $y + 56, self::MUTED, 'Inter-SemiBold.otf', 600);

        // Avatar with a glowing ring.
        $cx = 930; $cy = 290; $r = 150;
        $this->glow($cx, $cy, $r + 90, self::BLUE, 70);
        $this->circle($cx, $cy, $r + 12, 'FFFFFF');
        $this->circle($cx, $cy, $r + 6, self::BLUE);
        $this->avatar($d['avatar'] ?? null, $name, $cx - $r, $cy - $r, $r * 2);

        // Stat chips under the avatar.
        $this->stat($cx - 175, 480, (string) $sets, $sets === 1 ? 'set' : 'sets');
        $this->stat($cx + 15, 480, (string) $posts, $posts === 1 ? 'post' : 'posts');

        $this->cta('Open profile  →');

        return $this->jpeg();
    }

    /** The app itself (home page, anything without its own picture). */
    public function app(string $tagline = 'Flashcards, quizzes and games for your exams'): string
    {
        $this->background(self::BLUE);
        $this->header();

        $y = $this->pill(72, 150, 'FREE STUDY APP', self::YELLOW, self::NAVY);
        $y = $this->title($this->clean($tagline), 72, $y + 34, 560);
        $this->text('Made for Somali students', 26, 72, $y + 56, self::MUTED, 'Inter-SemiBold.otf', 560);
        $this->cta('Get it on Google Play  →');

        $this->flashcardStack(905, 335, 'Photosynthesis', 'How plants turn sunlight into food');

        return $this->jpeg();
    }

    // =================================================================
    // Layout pieces
    // =================================================================

    /** Navy gradient, two soft colour glows and a faint dot grid. */
    private function background(string $accent): void
    {
        $w = self::W * self::S;
        $h = self::H * self::S;
        $this->im = imagecreatetruecolor($w, $h);
        imagealphablending($this->im, true);
        imagesavealpha($this->im, true);

        // Diagonal gradient.
        [$r1, $g1, $b1] = $this->rgb(self::NAVY);
        [$r2, $g2, $b2] = $this->rgb(self::NAVY2);
        for ($y = 0; $y < $h; $y++) {
            $t = $y / $h;
            $c = imagecolorallocate(
                $this->im,
                (int) ($r1 + ($r2 - $r1) * $t),
                (int) ($g1 + ($g2 - $g1) * $t),
                (int) ($b1 + ($b2 - $b1) * $t),
            );
            imageline($this->im, 0, $y, $w, $y, $c);
        }

        $this->glow(1080, 40, 420, $accent, 55);
        $this->glow(120, 640, 300, self::YELLOW, 95);

        // Dot grid.
        $dot = $this->color('FFFFFF', 118);
        for ($y = 30; $y < self::H; $y += 34) {
            for ($x = 30; $x < self::W; $x += 34) {
                imagefilledellipse($this->im, $x * self::S, $y * self::S, 4 * self::S, 4 * self::S, $dot);
            }
        }
    }

    /** Logo mark + app name, top left. */
    private function header(): void
    {
        $this->roundRect(72, 56, 56, 56, 16, self::BLUE);
        if (is_file($this->logo) && ($q = @imagecreatefrompng($this->logo))) {
            $size = 34 * self::S;
            imagecopyresampled(
                $this->im, $q,
                (72 + 11) * self::S, (56 + 11) * self::S, 0, 0,
                $size, $size, imagesx($q), imagesy($q)
            );
        }
        $this->text($this->clean($this->brand), 30, 144, 96, 'FFFFFF', 'InterDisplay-ExtraBold.otf', 400);
    }

    /** Big bold title, shrinks to fit 3 lines. Returns the last baseline y. */
    private function title(string $title, int $x, int $top, int $maxW, array $sizes = [62, 56, 50, 44, 40]): int
    {
        foreach ($sizes as $size) {
            [$lines, $cut] = $this->wrap($title, 'InterDisplay-ExtraBold.otf', $size, $maxW, 3);
            if (!$cut) {
                break;
            }
        }
        $lh = (int) round($size * 1.18);
        $y = $top + $size;
        foreach ($lines as $i => $line) {
            $this->text($line, $size, $x, $y + $i * $lh, 'FFFFFF', 'InterDisplay-ExtraBold.otf');
        }

        return $y + (count($lines) - 1) * $lh;
    }

    /** Wrapped text block. Returns the last baseline y. */
    private function paragraph(string $s, int $size, int $x, int $top, int $maxW, int $maxLines, string $hex, string $font = 'Inter-Bold.otf'): int
    {
        [$lines] = $this->wrap($s, $font, $size, $maxW, $maxLines);
        $lh = (int) round($size * 1.35);
        $y = $top + $size;
        foreach ($lines as $i => $line) {
            $this->text($line, $size, $x, $y + $i * $lh, $hex, $font);
        }

        return $y + (count($lines) - 1) * $lh;
    }

    /** Rounded label. Returns its bottom y. */
    private function pill(int $x, int $y, string $label, string $bg, string $fg): int
    {
        $size = 18;
        // A long topic must not run over the cards on the right.
        while ($this->width($label, 'Inter-Bold.otf', $size) > 520) {
            $label = rtrim(mb_substr($label, 0, -2)) . '…';
        }
        $w = $this->width($label, 'Inter-Bold.otf', $size) + 36;
        $this->roundRect($x, $y, $w, 40, 20, $bg);
        $this->text($label, $size, $x + 18, $y + 27, $fg, 'Inter-Bold.otf');

        return $y + 40;
    }

    /** Blue button-like chip at the bottom left. */
    private function cta(string $label): void
    {
        $size = 24;
        $w = $this->width($label, 'Inter-Bold.otf', $size) + 56;
        $this->roundRect(72, 532, $w, 58, 29, self::BLUE);
        $this->text($label, $size, 100, 570, 'FFFFFF', 'Inter-Bold.otf');
    }

    /** Count + word in a glassy box. */
    private function stat(int $x, int $y, string $num, string $word): void
    {
        $this->roundRect($x, $y, 160, 76, 18, 'FFFFFF', 112);
        $this->text($num, 30, $x + 20, $y + 46, 'FFFFFF', 'InterDisplay-ExtraBold.otf');
        $nw = $this->width($num, 'InterDisplay-ExtraBold.otf', 30);
        $this->text($word, 20, $x + 28 + $nw, $y + 45, self::MUTED, 'Inter-SemiBold.otf');
    }

    /** Three tilted flashcards; the front one shows a term and its answer. */
    private function flashcardStack(int $cx, int $cy, string $term, string $def): void
    {
        $w = 400;
        $h = 260;
        $this->glow($cx, $cy, 300, self::BLUE, 75);

        $back = $this->cardImage($w, $h, '6B78F2');
        $this->paste($back, $cx + 40, $cy - 30, 12);

        $mid = $this->cardImage($w, $h, self::YELLOW);
        $this->paste($mid, $cx - 30, $cy - 5, -7);

        $front = $this->cardImage($w, $h, 'FFFFFF', function ($c, $w, $h) use ($term, $def) {
            [$t] = $this->wrapOn($term, 'InterDisplay-ExtraBold.otf', 34, $w - 72, 2);
            $y = 78;
            foreach ($t as $line) {
                $this->textOn($c, $line, 34, 36, $y, self::INK, 'InterDisplay-ExtraBold.otf');
                $y += 42;
            }
            imagefilledrectangle($c, 36 * self::S, ($y - 16) * self::S, ($w - 36) * self::S, ($y - 14) * self::S, $this->colorOn($c, 'E3E6F0'));
            [$dl] = $this->wrapOn($def, 'Inter-SemiBold.otf', 22, $w - 72, 3);
            $y += 20;
            foreach ($dl as $line) {
                $this->textOn($c, $line, 22, 36, $y, self::GREY, 'Inter-SemiBold.otf');
                $y += 30;
            }
        });
        $this->paste($front, $cx, $cy + 10, -2);
    }

    /** White speech card with the post text. */
    private function quoteCard(int $cx, int $cy, string $text, int $w, int $h): void
    {
        $this->glow($cx, $cy, 300, 'FF5C8A', 85);
        $card = $this->cardImage($w, $h, 'FFFFFF', function ($c, $w, $h) use ($text) {
            $this->textOn($c, '“', 120, 30, 120, self::BLUE, 'InterDisplay-ExtraBold.otf');
            [$lines] = $this->wrapOn($text, 'Inter-Bold.otf', 30, $w - 80, 5);
            $y = 150;
            foreach ($lines as $line) {
                $this->textOn($c, $line, 30, 40, $y, self::INK, 'Inter-Bold.otf');
                $y += 42;
            }
        });
        $this->paste($card, $cx, $cy, -3);
    }

    /** A photo in a white rounded frame, slightly tilted. */
    private function photoCard($img, int $cx, int $cy, int $w, int $h, float $angle): void
    {
        $this->glow($cx, $cy, 320, 'FF5C8A', 85);
        $card = $this->cardImage($w, $h, 'FFFFFF', function ($c, $w, $h) use ($img) {
            $pad = 14;
            $this->coverInto($c, $img, $pad, $pad, $w - 2 * $pad, $h - 2 * $pad, 16);
        });
        $this->paste($card, $cx, $cy, $angle);
    }

    /** Round avatar: the photo, or the first letter on blue. */
    private function avatar(?string $file, string $name, int $x, int $y, int $size): void
    {
        $img = $file ? $this->load($file) : null;
        if (!$img) {
            $this->circle($x + $size / 2, $y + $size / 2, $size / 2, self::BLUE);
            $letter = mb_strtoupper(mb_substr($name, 0, 1)) ?: '?';
            $fs = (int) ($size * 0.45);
            $lw = $this->width($letter, 'InterDisplay-ExtraBold.otf', $fs);
            $this->text($letter, $fs, (int) ($x + ($size - $lw) / 2), (int) ($y + $size / 2 + $fs * 0.36), 'FFFFFF', 'InterDisplay-ExtraBold.otf');

            return;
        }
        $this->coverInto($this->im, $img, $x, $y, $size, $size, $size / 2);
    }

    // =================================================================
    // Drawing helpers (all positions in 1x units)
    // =================================================================

    /** A card (rounded, soft shadow) on its own transparent image. */
    private function cardImage(int $w, int $h, string $hex, ?callable $draw = null)
    {
        $pad = 30; // room for the shadow
        $c = imagecreatetruecolor(($w + 2 * $pad) * self::S, ($h + 2 * $pad) * self::S);
        imagealphablending($c, false);
        imagefill($c, 0, 0, imagecolorallocatealpha($c, 0, 0, 0, 127));
        imagealphablending($c, true);
        imagesavealpha($c, true);

        // Shadow: a few soft layers.
        for ($i = 6; $i >= 1; $i--) {
            $this->roundRectOn($c, $pad - $i * 2, $pad - $i * 2 + 10, $w + $i * 4, $h + $i * 4, 22 + $i * 2, '000000', 118);
        }
        $this->roundRectOn($c, $pad, $pad, $w, $h, 22, $hex);

        if ($draw) {
            $inner = imagecreatetruecolor($w * self::S, $h * self::S);
            imagealphablending($inner, false);
            imagefill($inner, 0, 0, imagecolorallocatealpha($inner, 0, 0, 0, 127));
            imagealphablending($inner, true);
            imagesavealpha($inner, true);
            $draw($inner, $w, $h);
            imagecopy($c, $inner, $pad * self::S, $pad * self::S, 0, 0, $w * self::S, $h * self::S);
        }

        return $c;
    }

    /** Rotate a card image and centre it at (cx, cy). */
    private function paste($card, int $cx, int $cy, float $angle): void
    {
        $rot = imagerotate($card, $angle, imagecolorallocatealpha($card, 0, 0, 0, 127));
        imagealphablending($rot, true);
        imagesavealpha($rot, true);
        $rw = imagesx($rot);
        $rh = imagesy($rot);
        imagecopy($this->im, $rot, (int) ($cx * self::S - $rw / 2), (int) ($cy * self::S - $rh / 2), 0, 0, $rw, $rh);
    }

    /** Cover-crop $src into a rounded box on $dst. */
    private function coverInto($dst, $src, float $x, float $y, float $w, float $h, float $radius): void
    {
        $W = (int) ($w * self::S);
        $H = (int) ($h * self::S);
        $sw = imagesx($src);
        $sh = imagesy($src);
        $scale = max($W / $sw, $H / $sh);
        $cw = (int) ($W / $scale);
        $ch = (int) ($H / $scale);

        $box = imagecreatetruecolor($W, $H);
        imagealphablending($box, false);
        imagesavealpha($box, true);
        imagecopyresampled($box, $src, 0, 0, (int) (($sw - $cw) / 2), (int) (($sh - $ch) / 2), $W, $H, $cw, $ch);

        // Clear the corners outside the radius.
        $r = $radius * self::S;
        $clear = imagecolorallocatealpha($box, 0, 0, 0, 127);
        for ($py = 0; $py < $H; $py++) {
            $dy = $py < $r ? $r - $py : ($py > $H - $r ? $py - ($H - $r) : 0);
            if ($dy <= 0) {
                continue;
            }
            for ($px = 0; $px < $W; $px++) {
                $dx = $px < $r ? $r - $px : ($px > $W - $r ? $px - ($W - $r) : 0);
                if ($dx > 0 && $dx * $dx + $dy * $dy > $r * $r) {
                    imagesetpixel($box, $px, $py, $clear);
                }
            }
        }
        imagecopy($dst, $box, (int) ($x * self::S), (int) ($y * self::S), 0, 0, $W, $H);
    }

    /** Soft round glow made of see-through rings. */
    private function glow(int $cx, int $cy, int $radius, string $hex, int $alpha): void
    {
        $steps = 28;
        for ($i = $steps; $i >= 1; $i--) {
            $r = $radius * $i / $steps;
            $a = (int) min(127, 127 - (127 - $alpha) / $steps * 1.6);
            imagefilledellipse($this->im, $cx * self::S, $cy * self::S, (int) (2 * $r * self::S), (int) (2 * $r * self::S), $this->color($hex, $a));
        }
    }

    private function circle(float $cx, float $cy, float $r, string $hex): void
    {
        imagefilledellipse($this->im, (int) ($cx * self::S), (int) ($cy * self::S), (int) (2 * $r * self::S), (int) (2 * $r * self::S), $this->color($hex));
    }

    private function roundRect(float $x, float $y, float $w, float $h, float $r, string $hex, int $alpha = 0): void
    {
        $this->roundRectOn($this->im, $x, $y, $w, $h, $r, $hex, $alpha);
    }

    private function roundRectOn($im, float $x, float $y, float $w, float $h, float $r, string $hex, int $alpha = 0): void
    {
        $s = self::S;
        [$x, $y, $w, $h, $r] = [$x * $s, $y * $s, $w * $s, $h * $s, min($r * $s, $w * $s / 2, $h * $s / 2)];
        $c = $this->colorOn($im, $hex, $alpha);

        if ($alpha === 0) {
            imagefilledrectangle($im, (int) ($x + $r), (int) $y, (int) ($x + $w - $r), (int) ($y + $h), $c);
            imagefilledrectangle($im, (int) $x, (int) ($y + $r), (int) ($x + $w), (int) ($y + $h - $r), $c);
            foreach ([[$x + $r, $y + $r], [$x + $w - $r, $y + $r], [$x + $r, $y + $h - $r], [$x + $w - $r, $y + $h - $r]] as [$ex, $ey]) {
                imagefilledellipse($im, (int) $ex, (int) $ey, (int) (2 * $r), (int) (2 * $r), $c);
            }

            return;
        }

        // See-through: draw on a mask first so overlaps don't double up.
        $mw = (int) ceil($w);
        $mh = (int) ceil($h);
        $m = imagecreatetruecolor($mw, $mh);
        imagealphablending($m, false);
        imagefill($m, 0, 0, imagecolorallocatealpha($m, 0, 0, 0, 127));
        $mc = $this->colorOn($m, $hex, $alpha);
        imagefilledrectangle($m, (int) $r, 0, (int) ($mw - $r), $mh, $mc);
        imagefilledrectangle($m, 0, (int) $r, $mw, (int) ($mh - $r), $mc);
        imagealphablending($m, false);
        foreach ([[$r, $r], [$mw - $r, $r], [$r, $mh - $r], [$mw - $r, $mh - $r]] as [$ex, $ey]) {
            imagefilledellipse($m, (int) $ex, (int) $ey, (int) (2 * $r), (int) (2 * $r), $mc);
        }
        imagesavealpha($m, true);
        imagecopy($im, $m, (int) $x, (int) $y, 0, 0, $mw, $mh);
    }

    private function text(string $s, int $size, int $x, int $y, string $hex, string $font, ?int $maxW = null): void
    {
        if ($maxW !== null) {
            [$lines] = $this->wrap($s, $font, $size, $maxW, 1);
            $s = $lines[0] ?? '';
        }
        $this->textOn($this->im, $s, $size, $x, $y, $hex, $font);
    }

    private function textOn($im, string $s, int $size, int $x, int $y, string $hex, string $font): void
    {
        imagettftext($im, $size * 0.75 * self::S, 0, $x * self::S, $y * self::S, $this->colorOn($im, $hex), $this->font($font), $s);
    }

    private function width(string $s, string $font, int $size): int
    {
        $b = imagettfbbox($size * 0.75 * self::S, 0, $this->font($font), $s);

        return (int) ceil(($b[2] - $b[0]) / self::S);
    }

    /** Word-wrap into at most $maxLines; returns [lines, wasCut]. */
    private function wrap(string $s, string $font, int $size, int $maxW, int $maxLines): array
    {
        $words = preg_split('/\s+/u', trim($s)) ?: [];
        $lines = [];
        $line = '';
        foreach ($words as $word) {
            // A single word too long for a line: cut it.
            while ($this->width($word, $font, $size) > $maxW && mb_strlen($word) > 1) {
                $word = mb_substr($word, 0, -1);
            }
            $try = $line === '' ? $word : "$line $word";
            if ($this->width($try, $font, $size) <= $maxW) {
                $line = $try;
                continue;
            }
            $lines[] = $line;
            $line = $word;
        }
        if ($line !== '') {
            $lines[] = $line;
        }

        $cut = count($lines) > $maxLines;
        if ($cut) {
            $lines = array_slice($lines, 0, $maxLines);
            $last = $lines[$maxLines - 1];
            while ($last !== '' && $this->width($last . '…', $font, $size) > $maxW) {
                $last = mb_substr($last, 0, -1);
            }
            $lines[$maxLines - 1] = rtrim($last) . '…';
        }

        return [$lines ?: [''], $cut];
    }

    private function wrapOn(string $s, string $font, int $size, int $maxW, int $maxLines): array
    {
        return $this->wrap($s, $font, $size, $maxW, $maxLines);
    }

    /**
     * What the Inter font can draw. Anything else (emoji, Arabic, Amharic,
     * Chinese, rare signs) would show as an empty box.
     */
    private const DRAWABLE = '\x{20}-\x{7E}\x{A0}-\x{AC}\x{AE}-\x{36F}\x{370}-\x{4FF}\x{1E00}-\x{1FFE}'
        . '\x{2010}-\x{2027}\x{2030}-\x{2055}\x{2070}\x{2071}\x{2074}-\x{208E}\x{2090}-\x{209C}\x{20A0}-\x{20AF}\x{20B1}-\x{20B5}\x{20B8}-\x{20BA}\x{20BC}-\x{20BF}'
        . '\x{2103}\x{2109}\x{2113}\x{2116}\x{2122}\x{2126}\x{212A}\x{212B}\x{2150}-\x{217F}\x{2190}-\x{2199}\x{21D0}\x{21D2}\x{21D4}'
        . '\x{2202}\x{2205}\x{2206}\x{220F}\x{2211}\x{2212}\x{221A}\x{221E}\x{222B}\x{2236}\x{2248}\x{2260}\x{2264}\x{2265}\x{2295}-\x{2298}'
        . '\x{2460}-\x{2468}\x{25A0}-\x{25A2}\x{25AA}\x{25B2}\x{25B3}\x{25B6}\x{25CB}\x{25CF}';

    /** Text the font can draw, with single spaces. Falls back when nothing is left. */
    public function clean(?string $s, string $fallback = ''): string
    {
        $s = (string) $s;
        // "e" + accent as two characters becomes one "é".
        $s = \Normalizer::normalize($s) ?: $s;
        $s = preg_replace('/\s+/u', ' ', $s) ?? '';
        $s = preg_replace('/[^' . self::DRAWABLE . ']/u', '', $s) ?? '';
        $s = preg_replace('/\s+/u', ' ', $s) ?? '';
        // Loose dashes and dots at the ends. Not trim(): that cuts single
        // bytes and breaks signs like “ or ∫. "-5" and ".5" stay whole.
        $s = preg_replace('/^(?:(?!-[\p{L}\p{N}]|\.\p{N})[\s\-–—·|,.:;])+/u', '', $s) ?? '';
        $s = preg_replace('/[\s\-–—·|,.:;]+$/u', '', $s) ?? '';

        return $s !== '' ? $s : $fallback;
    }

    private function load(string $file)
    {
        if (!is_file($file) || filesize($file) > 15 * 1024 * 1024) {
            return null;
        }
        // A small file can hold a huge picture: opening it would use up the
        // server's memory. The preview is drawn without it then.
        $size = @getimagesize($file);
        if (!$size || $size[0] * $size[1] > self::MAX_PIXELS) {
            return null;
        }
        $data = @file_get_contents($file);

        return $data ? (@imagecreatefromstring($data) ?: null) : null;
    }

    private function jpeg(): string
    {
        $out = imagecreatetruecolor(self::W, self::H);
        imagecopyresampled($out, $this->im, 0, 0, 0, 0, self::W, self::H, self::W * self::S, self::H * self::S);
        ob_start();
        imageinterlace($out, true);
        imagejpeg($out, null, 86);

        return (string) ob_get_clean();
    }

    private function font(string $name): string
    {
        return $this->fontDir . DIRECTORY_SEPARATOR . $name;
    }

    private function color(string $hex, int $alpha = 0): int
    {
        return $this->colorOn($this->im, $hex, $alpha);
    }

    private function colorOn($im, string $hex, int $alpha = 0): int
    {
        [$r, $g, $b] = $this->rgb($hex);

        return imagecolorallocatealpha($im, $r, $g, $b, $alpha);
    }

    private function rgb(string $hex): array
    {
        return [hexdec(substr($hex, 0, 2)), hexdec(substr($hex, 2, 2)), hexdec(substr($hex, 4, 2))];
    }
}
