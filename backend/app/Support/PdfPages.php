<?php

namespace App\Support;

/**
 * Counts the pages of a PDF without a PDF library.
 *
 * Looks at the page objects and at the page tree's own total, also inside
 * compressed object streams (PDF 1.5+). Returns null when it can't tell:
 * damaged, not a PDF, or locked with a password.
 */
class PdfPages
{
    /** Most bytes one compressed stream may unpack to (stops zip bombs). */
    private const MAX_UNPACKED = 8 * 1024 * 1024;

    /** Most compressed object streams to open. */
    private const MAX_STREAMS = 500;

    public static function count(string $pdf): ?int
    {
        if (! str_contains(substr($pdf, 0, 1024), '%PDF-')) {
            return null;
        }

        [$objects, $total] = [0, 0];
        foreach (self::texts($pdf) as $text) {
            $objects += preg_match_all('~/Type\s*/Page(?![A-Za-z])~', $text);
            $total = max($total, self::treeTotal($text));
        }

        // A PDF that was edited can hold old copies of its pages, and one
        // that was cut can hold the old total: the smaller one is right.
        $pages = $objects && $total ? min($objects, $total) : max($objects, $total);

        return $pages ?: null;
    }

    /** The PDF without its binary streams, then every unpacked object stream. */
    private static function texts(string $pdf): \Generator
    {
        $plain = '';
        $packed = [];
        $at = 0;

        while (($start = strpos($pdf, 'stream', $at)) !== false) {
            $end = strpos($pdf, 'endstream', $start + 6);
            if ($end === false) {
                break;
            }
            $before = substr($pdf, $at, $start - $at);
            $plain .= $before . "\n";

            // The stream's own dictionary is just before it.
            $dict = substr($before, (int) strrpos($before, 'obj'));
            if (preg_match('~/Type\s*/ObjStm\b~', $dict) && count($packed) < self::MAX_STREAMS) {
                $packed[] = [$start + 6, $end - $start - 6];
            }
            $at = $end + 9;
        }

        yield $plain . substr($pdf, $at);

        foreach ($packed as [$from, $length]) {
            $data = preg_replace('/^\r?\n/', '', substr($pdf, $from, $length), 1);
            $text = @gzuncompress((string) $data, self::MAX_UNPACKED);
            if (is_string($text)) {
                yield $text;
            }
        }
    }

    /** Biggest /Count in a page-tree dictionary (bookmarks have one too). */
    private static function treeTotal(string $text): int
    {
        preg_match_all('~<<|>>|/Type\s*/Pages\b|/Count\s+(\d{1,6})~', $text, $tokens, PREG_SET_ORDER);

        $best = 0;
        $open = [];
        foreach ($tokens as $token) {
            $depth = count($open) - 1;
            if ($token[0] === '<<') {
                $open[] = ['tree' => false, 'count' => 0];
            } elseif ($token[0] === '>>') {
                $dict = array_pop($open);
                if ($dict && $dict['tree']) {
                    $best = max($best, $dict['count']);
                }
            } elseif ($depth >= 0 && isset($token[1])) {
                $open[$depth]['count'] = (int) $token[1];
            } elseif ($depth >= 0) {
                $open[$depth]['tree'] = true;
            }
        }

        return $best;
    }
}
