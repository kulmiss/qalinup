<?php

namespace App\Support;

use BaconQrCode\Common\ErrorCorrectionLevel;
use BaconQrCode\Encoder\Encoder;

/** A QR code as a small inline SVG (black on white, so every phone reads it). */
class QrCode
{
    public static function svg(string $text, string $label): string
    {
        $matrix = Encoder::encode($text, ErrorCorrectionLevel::L())->getMatrix();
        $size = $matrix->getWidth();
        $path = '';

        for ($y = 0; $y < $size; $y++) {
            for ($x = 0; $x < $size; $x++) {
                $start = $x;
                while ($x < $size && $matrix->get($x, $y) === 1) {
                    $x++;
                }
                if ($x > $start) {
                    $run = $x - $start;
                    $path .= "M{$start} {$y}h{$run}v1h-{$run}z";
                }
            }
        }

        $box = $size + 8; // 4 empty squares around it, as the standard asks

        return "<svg class=\"qr\" viewBox=\"-4 -4 {$box} {$box}\" role=\"img\" aria-label=\"" . e($label) . '" shape-rendering="crispEdges">'
            . "<path fill=\"#fff\" d=\"M-4-4h{$box}v{$box}h-{$box}z\"/><path d=\"{$path}\"/></svg>";
    }
}
