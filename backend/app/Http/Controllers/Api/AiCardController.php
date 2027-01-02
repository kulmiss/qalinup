<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AiRequest;
use App\Models\Config;
use App\Models\User;
use App\Services\AiCardException;
use App\Services\AiCardMaker;
use App\Support\ApiLogging;
use App\Support\PdfPages;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Validator;

/**
 * Make cards from a photo or PDF. The answer is only a suggestion: the
 * user checks the cards and saves them with the normal study-sets endpoint.
 * The uploaded file is never kept.
 */
class AiCardController extends Controller
{
    use ApiLogging;

    private const SCOPE = 'AI_CARDS';

    private const MAX_IMAGE_KB = 8 * 1024;
    private const MAX_PDF_KB = 10 * 1024;
    private const MAX_PDF_PAGES = 20;

    private const DEFAULT_CARDS = 30;
    private const MAX_CARDS = 60;

    /** Bigger photos are made smaller first (the AI has its own limits). */
    private const SEND_MAX_BYTES = 3_500_000;
    private const SEND_MAX_SIDE = 4000;
    private const SHRINK_TO = 2000;
    private const MAX_PIXELS = 50_000_000;

    public function __construct(private readonly AiCardMaker $ai)
    {
    }

    /** How many are left this month. GET /api/v1/ai/cards */
    public function show(Request $request): JsonResponse
    {
        return response()->json(['status' => true, 'data' => $this->usage($request->user())]);
    }

    /**
     * POST /api/v1/ai/cards  multipart: file, language? (en|so), max_cards?, client_id?
     *
     * client_id: the app's own id (uuid) for this file. When the answer got
     * lost and the app sends it again, it gets the same cards, counted once.
     */
    public function store(Request $request): JsonResponse
    {
        if (! $this->enabled()) {
            return $this->no(403, 'Making cards with AI is turned off right now.');
        }

        $isPdf = $request->file('file') instanceof UploadedFile
            && $request->file('file')->isValid()
            && $request->file('file')->getMimeType() === 'application/pdf';

        $validator = Validator::make($request->all(), [
            'file'      => ['bail', 'required', 'file', 'mimes:jpg,jpeg,png,webp,pdf', 'max:' . ($isPdf ? self::MAX_PDF_KB : self::MAX_IMAGE_KB)],
            'language'  => 'nullable|string|in:en,so',
            'max_cards' => 'nullable|integer|min:1|max:' . self::MAX_CARDS,
            'client_id' => 'bail|nullable|string|uuid',
        ], [
            'file.required' => 'Choose a photo or a PDF.',
            'file.file'     => 'Choose a photo or a PDF.',
            'file.uploaded' => 'The file could not be uploaded. It may be too big.',
            'file.mimes'    => 'Only JPG, PNG and WebP photos or PDF files work.',
            'file.max'      => $isPdf ? 'The PDF must be 10 MB or smaller.' : 'The photo must be 8 MB or smaller.',
        ]);
        if ($validator->fails()) {
            return $this->no(422, $validator->errors()->first(), ['errors' => $validator->errors()]);
        }

        // One at a time per user, so two quick uploads can't both use the
        // last one of the month.
        $user = $request->user();
        $lock = Cache::lock("ai-cards:{$user->id}", 120);
        if (! $lock->get()) {
            return $this->no(429, 'Your last file is still being read. Wait a moment.');
        }

        try {
            return $this->read($request, $user, $isPdf);
        } catch (\Throwable $e) {
            return $this->fail($request, self::SCOPE, $e, [], 'Failed to make cards');
        } finally {
            $lock->release();
            @unlink($request->file('file')->getRealPath());
        }
    }

    private function read(Request $request, User $user, bool $isPdf): JsonResponse
    {
        $sent = $request->filled('client_id')
            ? "ai-cards-made:{$user->id}:" . strtolower($request->input('client_id'))
            : null;
        if ($sent && ($cards = Cache::get($sent))) {
            return $this->made($cards, $user);
        }

        $usage = $this->usage($user);
        if ($usage['remaining_this_month'] < 1) {
            return $this->limitReached($usage);
        }

        $file = $request->file('file');
        $data = (string) file_get_contents($file->getRealPath());
        $mime = (string) $file->getMimeType();
        $pages = 1;

        if ($isPdf) {
            $pages = PdfPages::count($data);
            if ($pages === null) {
                return $this->no(422, "We couldn't read this PDF. It may be damaged or locked with a password.");
            }
            if ($pages > self::MAX_PDF_PAGES) {
                return $this->no(422, 'The PDF can have at most 20 pages.');
            }
        } else {
            [$data, $mime] = $this->fitPhoto($data, $mime);
            if ($data === null) {
                return $this->no(422, "We couldn't read this photo. Try another one.");
            }
        }

        $log = ['user_id' => $user->id, 'kind' => $isPdf ? 'pdf' : 'image', 'pages' => $pages];

        try {
            $made = $this->ai->make(
                $data,
                $mime,
                $request->input('language'),
                (int) ($request->input('max_cards') ?? self::DEFAULT_CARDS),
            );
        } catch (AiCardException $e) {
            $down = $e->getCode() === 503;
            AiRequest::create($log + [
                'status'        => $down ? AiRequest::FAILED : AiRequest::EMPTY,
                'input_tokens'  => $e->usage[0] ?? null,
                'output_tokens' => $e->usage[1] ?? null,
            ]);
            $this->warn($request, self::SCOPE, 'No cards made', ['why' => $e->getMessage()] + $log);

            // ai_unavailable: the app shows this message instead of its
            // "server maintenance" screen, which it shows for other 503s.
            return $down
                ? $this->no(503, "The AI isn't answering right now. Try again in a minute.", ['ai_unavailable' => true])
                : $this->no(422, "We couldn't find any text to turn into cards.");
        }

        AiRequest::create($log + [
            'status'        => AiRequest::SUCCESS,
            'input_tokens'  => $made['input_tokens'],
            'output_tokens' => $made['output_tokens'],
        ]);
        if ($sent) {
            rescue(fn () => Cache::put($sent, $made['cards'], now()->addDay()));
        }
        $this->note($request, self::SCOPE, 'Cards made', $log + ['cards' => count($made['cards'])]);

        return $this->made($made['cards'], $user);
    }

    private function made(array $cards, User $user): JsonResponse
    {
        return response()->json([
            'status' => true,
            'data'   => ['cards' => $cards] + $this->usage($user),
        ]);
    }

    private function enabled(): bool
    {
        return Config::getBool('ai_cards_enabled', true) && $this->ai->isReady();
    }

    /** This calendar month's numbers. */
    private function usage(User $user): array
    {
        $limit = max(0, $user->is_premium
            ? Config::getInt('ai_cards_plus_per_month', 50)
            : Config::getInt('ai_cards_free_per_month', 3));

        $used = AiRequest::where('user_id', $user->id)
            ->where('status', AiRequest::SUCCESS)
            ->where('created_at', '>=', now()->startOfMonth())
            ->count();

        return [
            'enabled'              => $this->enabled(),
            'limit_per_month'      => $limit,
            'used_this_month'      => $used,
            'remaining_this_month' => max(0, $limit - $used),
            'is_premium'           => (bool) $user->is_premium,
        ];
    }

    private function limitReached(array $usage): JsonResponse
    {
        $plus = ['app' => Config::appName(), 'count' => Config::getInt('ai_cards_plus_per_month', 50)];

        return $this->no(
            429,
            $usage['is_premium']
                ? __("You've used AI cards :count times this month, the most you can. It starts again next month.", ['count' => $usage['limit_per_month']])
                : __("You've used all your free AI cards this month. With :app Plus you get :count a month.", $plus),
            ['limit_reached' => true, 'premium_required' => ! $usage['is_premium'], 'data' => $usage],
        );
    }

    private function no(int $status, string $message, array $extra = []): JsonResponse
    {
        return response()->json(['status' => false, 'message' => $message] + $extra, $status);
    }

    /**
     * The photo, upright, and made smaller when it's too big for the AI.
     * [null, ''] when it isn't a readable photo.
     *
     * @return array{0: ?string, 1: string}
     */
    private function fitPhoto(string $data, string $mime): array
    {
        $size = @getimagesizefromstring($data);
        if (! $size || $size[0] < 1 || $size[1] < 1) {
            return [null, ''];
        }

        [$width, $height] = $size;
        $side = max($width, $height);
        $turn = $this->turn($data, $mime);
        if ($turn === 0 && strlen($data) <= self::SEND_MAX_BYTES && $side <= self::SEND_MAX_SIDE) {
            return [$data, $mime];
        }
        if ($width * $height > self::MAX_PIXELS) {
            return [null, '']; // opening it would use up the server's memory
        }

        @ini_set('memory_limit', '512M'); // this request only
        $photo = @imagecreatefromstring($data);
        if (! $photo) {
            return [null, ''];
        }

        $scale = min(1, self::SHRINK_TO / $side);
        $w = max(1, (int) round($width * $scale));
        $h = max(1, (int) round($height * $scale));
        $small = imagecreatetruecolor($w, $h);
        // White behind see-through pictures, else black text turns invisible.
        imagefill($small, 0, 0, imagecolorallocate($small, 255, 255, 255));
        imagecopyresampled($small, $photo, 0, 0, 0, 0, $w, $h, $width, $height);

        if ($turn !== 0) {
            $small = imagerotate($small, $turn, 0) ?: $small;
        }

        ob_start();
        imagejpeg($small, null, 82);

        return [(string) ob_get_clean(), 'image/jpeg'];
    }

    /**
     * Phones often save a photo sideways with a note (EXIF) how to turn it.
     * Making it smaller drops that note, so we turn it ourselves.
     *
     * @return int degrees for imagerotate (counterclockwise), 0 = upright
     */
    private function turn(string $data, string $mime): int
    {
        if ($mime !== 'image/jpeg' || ! function_exists('exif_read_data')) {
            return 0;
        }
        $exif = @exif_read_data('data://image/jpeg;base64,' . base64_encode($data));

        return match ((int) ($exif['Orientation'] ?? 1)) {
            3 => 180,
            6 => 270,
            8 => 90,
            default => 0,
        };
    }
}
