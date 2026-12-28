<?php

namespace App\Support;

/**
 * Removes the hidden notes a phone writes into a photo (EXIF, XMP, IPTC):
 * the GPS place, the phone model, the time. The picture itself is not
 * touched, so nothing gets blurry. Which way is up is kept.
 *
 * JPEG, PNG and WebP. Other files, and files it can't read, stay as they are.
 */
class PhotoPrivacy
{
    /** Cleans the file in place. True when something was removed. */
    public static function cleanFile(string $path): bool
    {
        $data = @file_get_contents($path);
        if (! is_string($data) || $data === '') {
            return false;
        }

        $clean = self::clean($data);
        if ($clean === $data) {
            return false;
        }

        // Written next to it first, so a full disk can't leave half a photo.
        $temp = $path . '.clean';
        if (@file_put_contents($temp, $clean) !== strlen($clean)) {
            @unlink($temp);

            return false;
        }
        @chmod($temp, (int) @fileperms($path) & 0777);

        if (! @rename($temp, $path)) {
            @unlink($temp);

            return false;
        }

        return true;
    }

    /** The photo without its notes, or the same bytes when there's nothing to remove. */
    public static function clean(string $data): string
    {
        return match (true) {
            str_starts_with($data, "\xFF\xD8\xFF") => self::jpeg($data),
            str_starts_with($data, "\x89PNG\r\n\x1A\n") => self::png($data),
            str_starts_with($data, 'RIFF') && substr($data, 8, 4) === 'WEBP' => self::webp($data),
            default => null,
        } ?? $data;
    }

    /** Null = not a normal JPEG. */
    private static function jpeg(string $data): ?string
    {
        $out  = "\xFF\xD8";
        $at   = 2;
        $turn = 1;
        $size = strlen($data);

        while ($at + 4 <= $size) {
            if ($data[$at] !== "\xFF") {
                return null;
            }
            $marker = ord($data[$at + 1]);
            if ($marker === 0xFF) { // filler byte
                $at++;

                continue;
            }
            $length = unpack('n', $data, $at + 2)[1];
            if ($length < 2 || $at + 2 + $length > $size) {
                return null;
            }
            $part = substr($data, $at, $length + 2);
            $at  += $length + 2;

            // APP1 = EXIF and XMP, APP13 = IPTC, COM = comment.
            if ($marker === 0xE1) {
                $turn = $turn === 1 ? self::orientation(substr($part, 4)) : $turn;

                continue;
            }
            if ($marker === 0xED || $marker === 0xFE) {
                continue;
            }
            $out .= $part;

            if ($marker !== 0xDA) {
                continue;
            }

            // The picture data: up to the next real marker (FF00 and
            // FFD0-FFD7 belong to the picture).
            $from = $at;
            do {
                $at = strpos($data, "\xFF", $at);
                if ($at === false || $at + 1 >= $size) {
                    return null; // cut off: leave it alone
                }
                $next = ord($data[$at + 1]);
                $inside = $next === 0x00 || ($next >= 0xD0 && $next <= 0xD7);
                $at += $inside ? 2 : 0;
            } while ($inside);
            $out .= substr($data, $from, $at - $from);

            if ($next === 0xD9) {
                // What follows the end is not the picture (phones add more
                // photos and notes there, with their own GPS place).
                return self::withOrientation($out . "\xFF\xD9", $turn);
            }
        }

        return null;
    }

    /** 1-8 from an EXIF block; 1 (upright) when it has none. */
    private static function orientation(string $exif): int
    {
        if (! str_starts_with($exif, "Exif\0\0")) {
            return 1;
        }
        $tiff = substr($exif, 6);
        [$short, $long] = match (substr($tiff, 0, 2)) {
            'II'    => ['v', 'V'],
            'MM'    => ['n', 'N'],
            default => [null, null],
        };
        if (! $short || strlen($tiff) < 10) {
            return 1;
        }

        $start = unpack($long, $tiff, 4)[1];
        if ($start + 2 > strlen($tiff)) {
            return 1;
        }
        $count = unpack($short, $tiff, $start)[1];
        for ($i = 0; $i < $count; $i++) {
            $entry = $start + 2 + $i * 12;
            if ($entry + 12 > strlen($tiff)) {
                break;
            }
            if (unpack($short, $tiff, $entry)[1] === 0x0112) {
                $value = unpack($short, $tiff, $entry + 8)[1];

                return $value >= 1 && $value <= 8 ? $value : 1;
            }
        }

        return 1;
    }

    /** Puts back only "which way is up", for photos saved sideways. */
    private static function withOrientation(string $jpeg, int $turn): string
    {
        if ($turn === 1) {
            return $jpeg;
        }
        $exif = "Exif\0\0MM\0\x2A" . pack('N', 8)      // header, first list at 8
            . pack('n', 1)                              // one entry
            . pack('nnNnn', 0x0112, 3, 1, $turn, 0)     // Orientation
            . pack('N', 0);                             // no more lists
        $block = "\xFF\xE1" . pack('n', strlen($exif) + 2) . $exif;

        // After the JFIF block (APP0) when there is one: it must come first.
        $at = 2;
        if (substr($jpeg, 2, 2) === "\xFF\xE0") {
            $at += 2 + unpack('n', $jpeg, 4)[1];
        }

        return substr($jpeg, 0, $at) . $block . substr($jpeg, $at);
    }

    private static function png(string $data): ?string
    {
        $out  = substr($data, 0, 8);
        $at   = 8;
        $size = strlen($data);

        while ($at + 12 <= $size) {
            $length = unpack('N', $data, $at)[1];
            $type   = substr($data, $at + 4, 4);
            if ($at + 12 + $length > $size) {
                return null;
            }
            if (! in_array($type, ['eXIf', 'tEXt', 'zTXt', 'iTXt', 'tIME'], true)) {
                $out .= substr($data, $at, 12 + $length);
            }
            if ($type === 'IEND') {
                return $out;
            }
            $at += 12 + $length;
        }

        return null;
    }

    private static function webp(string $data): ?string
    {
        $out = '';
        $at  = 12;
        $end = min(strlen($data), 8 + unpack('V', $data, 4)[1]);

        while ($at + 8 <= $end) {
            $type   = substr($data, $at, 4);
            $length = unpack('V', $data, $at + 4)[1];
            if ($at + 8 + $length > $end) {
                return null;
            }
            $part = substr($data, $at, 8 + $length + ($length & 1));
            $at  += 8 + $length + ($length & 1);

            if ($type === 'EXIF' || $type === 'XMP ') {
                continue;
            }
            if ($type === 'VP8X' && $length >= 1) {
                // Its first byte says which notes are inside: none now.
                $part[8] = chr(ord($part[8]) & ~0x0C);
            }
            $out .= $part;
        }

        return $out === '' ? null : 'RIFF' . pack('V', strlen($out) + 4) . 'WEBP' . $out;
    }
}
