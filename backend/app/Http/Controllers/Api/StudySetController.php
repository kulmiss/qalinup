<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Flashcard;
use App\Models\FlashcardBookmark;
use App\Models\FlashcardProgress;
use App\Models\StudySet;
use App\Models\StudySetBookmark;
use App\Services\AchievementService;
use App\Support\ApiLogging;
use App\Support\Race;
use App\Support\ResolvesAppConfig;
use App\Support\ResolvesTopics;
use Illuminate\Contracts\Cache\LockTimeoutException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use App\Models\MatchScore;
use App\Models\SpeedRoundScore;

class StudySetController extends Controller
{
    use ApiLogging, ResolvesAppConfig, ResolvesTopics;

    /** Author fields sent with every set. */
    private const AUTHOR = 'user:id,name,photo,premium_until';

    private const SET_RULES = [
        'title'                   => 'required|string|max:255',
        'description'             => 'nullable|string|max:2000',
        'visible_to'              => 'required|in:everyone,just_me,people_with_link',
        // everyone = anyone who can see the set may edit its cards.
        // (people_with_permission: old value, treated as just_me.)
        'editable_by'             => 'required|in:just_me,everyone,people_with_permission',
        'flashcards'              => 'required|array|min:2|max:1000',
        'flashcards.*.term'       => 'required|string|max:255',
        'flashcards.*.definition' => 'required|string|max:5000',
        'flashcards.*.image_path' => 'nullable|string|max:255',
    ];

    private function withDetails(StudySet $set): StudySet
    {
        return $set->fresh()
            ->load(['flashcards', self::AUTHOR, 'topics'])
            ->loadCount('flashcards');
    }

    /** Unlock achievements after the response is sent (never slows the request). */
    private function checkAchievements(int $userId, array $metrics): void
    {
        dispatch(fn() => app(AchievementService::class)->check($userId, $metrics))
            ->afterResponse();
    }

    /**
     * Only accept an image the user uploaded themselves
     * (POST /flashcards/images → flashcards/{userId}/…) that still exists.
     */
    /**
     * You may edit a set if it's yours, or if its owner lets anyone who
     * can see it edit (and it isn't private). Seeing it only through a
     * class isn't enough: students never change the teacher's cards.
     */
    private function canEdit(StudySet $set, int $me): bool
    {
        return $set->user_id === $me
            || ($set->editable_by === 'everyone' && $set->isOpenWithoutSharing($me));
    }

    private function cleanImagePath($path, int $me): ?string
    {
        if (!is_string($path) || $path === '') {
            return null;
        }
        if (!str_starts_with($path, "flashcards/{$me}/") || str_contains($path, '..')) {
            return null;
        }
        return Storage::disk('public')->exists($path) ? $path : null;
    }

    /**
     * Your own set with the same title (ignoring case and spaces) and the
     * same cards (same terms and definitions, in any order), if any.
     */
    private function findDuplicate(int $me, ?string $title, array $cards): ?StudySet
    {
        $title = $this->normalize($title);
        $fingerprint = $this->cardsFingerprint($cards);

        return StudySet::where('user_id', $me)
            ->whereRaw('LOWER(TRIM(title)) = ?', [mb_strtolower(trim((string) $title))])
            ->with('flashcards:id,study_set_id,term,definition,position')
            ->get()
            ->first(fn (StudySet $set) => $this->normalize($set->title) === $title
                && $this->cardsFingerprint($set->flashcards->toArray()) === $fingerprint);
    }

    /** Same cards = same fingerprint, whatever the order or spacing. */
    private function cardsFingerprint(array $cards): string
    {
        $pairs = array_map(
            fn ($c) => $this->normalize($c['term'] ?? '') . "\x1F" . $this->normalize($c['definition'] ?? ''),
            array_values($cards),
        );
        sort($pairs);

        return md5(implode("\x1E", $pairs));
    }

    private function normalize(?string $text): string
    {
        return mb_strtolower(trim(preg_replace('/\s+/u', ' ', (string) $text)));
    }

    /** Delete image files that are no longer used by any card. */
    private function deleteImages(array $paths): void
    {
        $paths = array_values(array_filter(array_unique($paths)));
        if (!$paths) {
            return;
        }
        $stillUsed = Flashcard::whereIn('image_path', $paths)->pluck('image_path')->all();
        $unused = array_diff($paths, $stillUsed);
        if ($unused) {
            Storage::disk('public')->delete($unused);
        }
    }

    /**
     * List the authenticated user's study sets.
     * GET /api/v1/study-sets?search=&per_page=
     */
    public function index(Request $request)
    {
        try {
            $me = $request->user()->id;
            $perPage = max(1, min((int) $request->query('per_page', 20), 50));

            $sets = StudySet::query()
                ->where('user_id', $me)
                ->when(is_string($search = $request->query('search')) ? mb_substr(trim($search), 0, 100) : '', function ($q, $search) {
                    $q->where('title', 'like', '%' . addcslashes($search, '%_\\') . '%');
                })
                ->withCount('flashcards')
                ->withCount(StudySet::progressCounts($me))
                ->with(self::AUTHOR)
                ->latest()
                ->orderByDesc('id') // same-second items: stable pages
                ->paginate($perPage);

            return response()->json([
                'status' => true,
                'data'    => $sets->items(),
                'meta'    => [
                    'current_page' => $sets->currentPage(),
                    'last_page'    => $sets->lastPage(),
                    'per_page'     => $sets->perPage(),
                    'total'        => $sets->total(),
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_INDEX', $e, [], 'Failed to load study sets');
        }
    }


    /**
     * Sets you've started (a study session or any card progress),
     * most recently studied first.
     * GET /api/v1/study-sets/recent?per_page=
     */
    public function recent(Request $request)
    {
        try {
            $me = $request->user()->id;
            $perPage = max(1, min((int) $request->query('per_page', 20), 50));

            // Last flashcards session per set.
            $sessions = DB::table('study_sessions')
                ->where('user_id', $me)
                ->select('study_set_id', DB::raw('MAX(created_at) as last_studied_at'))
                ->groupBy('study_set_id');

            // Last card progress per set (flashcards + test).
            $progress = DB::table('flashcard_progress as fp')
                ->join('flashcards as f', 'f.id', '=', 'fp.flashcard_id')
                ->where('fp.user_id', $me)
                ->select('f.study_set_id', DB::raw('MAX(fp.updated_at) as last_studied_at'))
                ->groupBy('f.study_set_id');

            // Latest of the two per set.
            $activity = DB::query()
                ->fromSub($sessions->unionAll($progress), 'a')
                ->select('study_set_id', DB::raw('MAX(last_studied_at) as last_studied_at'))
                ->groupBy('study_set_id');

            $sets = StudySet::query()
                ->joinSub($activity, 'r', 'r.study_set_id', '=', 'study_sets.id')
                // Hide sets that went private since you studied them.
                ->openableBy($me)
                ->select('study_sets.*', 'r.last_studied_at')
                ->withCount('flashcards')
                ->withCount(StudySet::progressCounts($me))
                ->with(self::AUTHOR)
                ->orderByDesc('r.last_studied_at')
                ->orderByDesc('study_sets.id') // same-second items: stable pages
                ->paginate($perPage);

            $data = collect($sets->items())->map(function (StudySet $s) use ($me) {
                $row = $s->toArray();
                $row['last_studied_at'] = $s->last_studied_at
                    ? \Illuminate\Support\Carbon::parse($s->last_studied_at)->toIso8601ZuluString()
                    : null;
                $row['is_mine'] = $s->user_id === $me;
                return $row;
            });

            return response()->json([
                'status' => true,
                'data'    => $data,
                'meta'    => [
                    'current_page' => $sets->currentPage(),
                    'last_page'    => $sets->lastPage(),
                    'per_page'     => $sets->perPage(),
                    'total'        => $sets->total(),
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_RECENT', $e, [], 'Failed to load recent sets');
        }
    }

    /**
     * One study set with its cards, YOUR per-card progress, YOUR stars,
     * whether YOU saved the set and which modes YOU played on it.
     * GET /api/v1/study-sets/{id}
     */
    public function show(Request $request, $id)
    {
        try {
            $me = $request->user()->id;

            // {id} is the set id, or the share code from a link (/s/aB3xK9pQ2m).
            $byLink = !ctype_digit((string) $id);

            $query = StudySet::with(['flashcards', self::AUTHOR])->withCount('flashcards');

            // Private sets are invisible to anyone but the owner; link-only
            // sets need the link (or to have been opened with it before).
            $set = $byLink
                ? $query->openableByCode((string) $id, $me)->first()
                : $query->openableBy($me)->find($id);

            if ($set && $byLink) {
                $set->rememberLinkAccess($me);
            }

            if (!$set) {
                return response()->json([
                    'status' => false,
                    'message' => 'Study set not found',
                ], 404);
            }

            $cardIds = $set->flashcards->pluck('id');

            // {flashcard_id: "mastered" | "learning"} — missing = not studied.
            $progress = FlashcardProgress::where('user_id', $me)
                ->whereIn('flashcard_id', $cardIds)
                ->pluck('status', 'flashcard_id');

            // Your starred cards: [12, 15]
            $bookmarks = FlashcardBookmark::where('user_id', $me)
                ->whereIn('flashcard_id', $cardIds)
                ->pluck('flashcard_id')
                ->values();

            $data = $set->toArray();
            $data['progress']  = (object) $progress->all(); // {} not [] when empty
            $data['bookmarks'] = $bookmarks;

            // Whether YOU saved this whole set.
            // Yours, and whether YOU may edit it (the ✏️ on the set page).
            $data['is_mine']  = $set->user_id === $me;
            $data['can_edit'] = $this->canEdit($set, $me);

            $data['is_saved'] = StudySetBookmark::where('user_id', $me)
                ->where('study_set_id', $set->id)
                ->exists();

            // Modes YOU ever played on this set: ["flashcards", "match", …]
            // Free users get one play per game, so this drives the 🔒.
            $data['modes_played'] = StudySessionController::modesPlayed($me, $set->id);

            // Same, but only since your last "Reset progress": the ✓.
            $data['modes_done'] = StudySessionController::modesPlayed($me, $set->id, sinceReset: true);

            // Players on each game's leaderboard (the 🏆 on the modes).
            $data['leaderboards'] = [
                'match'       => MatchScore::board($set->id, $me)->count(),
                'speed_round' => SpeedRoundScore::board($set->id, $me)
                    ->distinct()
                    ->count('user_id'),
            ];

            return response()->json([
                'status' => true,
                'data'    => $data,
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_SHOW', $e, [], 'Failed to load study set');
        }
    }

    /**
     * Create a study set with flashcards and topics.
     * POST /api/v1/study-sets  JSON: …set fields, flashcards[] (term,
     * definition, image_path?), topics[]?
     */
    public function store(Request $request)
    {
        [$topicRules, $topicMessages] = $this->topicRules();

        $validator = Validator::make(
            $request->all(),
            self::SET_RULES + $topicRules,
            $topicMessages,
        );

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $me = $request->user()->id;

        $topicIds = $this->resolveTopics($request->input('topics', []), $me);
        if (is_string($topicIds)) {
            return response()->json(['status' => false, 'message' => $topicIds], 422);
        }

        // One save at a time per user: a double tap waits for the first
        // save, then finds it as a duplicate below instead of making two.
        try {
            return Cache::lock("study-set-store:{$me}", 30)
                ->block(15, fn () => $this->createSet($request, $me, $topicIds));
        } catch (LockTimeoutException) {
            return response()->json([
                'status' => false,
                'message' => 'Your set is still being saved. Please wait a moment.',
            ], 429);
        }
    }

    /** Creates the set (called inside the per-user lock). */
    private function createSet(Request $request, int $me, array $topicIds)
    {
        // Same title and same cards as a set you already have: don't copy it.
        if ($existing = $this->findDuplicate($me, $request->title, $request->flashcards)) {
            return response()->json([
                'status'  => false,
                'message'  => 'You already have this set.',
                'duplicate' => true,
                'data'     => ['existing_id' => $existing->id],
            ], 422);
        }

        try {
            $images = 0;

            $studySet = Race::run(function () use ($request, $me, $topicIds, &$images) {
                $images = 0;
                $studySet = StudySet::create([
                    'user_id'     => $me,
                    'title'       => $request->title,
                    'description' => $request->description,
                    'visible_to'  => $request->visible_to,
                    'editable_by' => $request->editable_by,
                ]);

                foreach ($request->flashcards as $index => $card) {
                    $image = $this->cleanImagePath($card['image_path'] ?? null, $me);
                    if ($image) {
                        $images++;
                    }

                    Flashcard::create([
                        'study_set_id' => $studySet->id,
                        'term'         => $card['term'],
                        'definition'   => $card['definition'],
                        'image_path'   => $image,
                        'position'     => $index,
                    ]);
                }

                $studySet->topics()->sync($topicIds);

                return $studySet;
            });

            $this->note($request, 'STUDYSET_STORE', 'Study set created', [
                'study_set_id' => $studySet->id,
                'cards'        => count($request->flashcards),
                'images'       => $images,
                'topics'       => count($topicIds),
            ]);

            $this->checkAchievements($me, ['sets_created', 'cards_created', 'topics_used', 'largest_set']);

            return response()->json([
                'status' => true,
                'message' => 'Study set created successfully',
                'data'    => $this->withDetails($studySet),
            ], 201);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_STORE', $e, [], 'Failed to create study set');
        }
    }

    /**
     * Update the user's own study set and sync its flashcards.
     * PUT /api/v1/study-sets/{id}  — JSON, same shape as store(), plus
     * topics_sent=true + topics[] to replace the topic list.
     * Cards with an `id` are updated, cards without one are created,
     * and cards missing from the list are deleted. A card's image_path
     * replaces its image; null/missing removes it.
     *
     * Two people can edit a set at the same time. Newer apps send
     * loaded_card_ids (the cards they started from) and unchanged_card_ids
     * (the ones not touched), so a save doesn't undo what the other did.
     */
    public function update(Request $request, $id)
    {
        [$topicRules, $topicMessages] = $this->topicRules();

        $validator = Validator::make(
            $request->all(),
            self::SET_RULES + [
                'flashcards.*.id'      => 'nullable|integer',
                'loaded_card_ids'      => 'nullable|array|max:5000',
                'loaded_card_ids.*'    => 'integer',
                'unchanged_card_ids'   => 'nullable|array|max:5000',
                'unchanged_card_ids.*' => 'integer',
            ] + $topicRules,
            $topicMessages,
        );

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $me = $request->user()->id;

        // Yours, or shared for editing. Anything else looks like it doesn't exist.
        $studySet = StudySet::find($id);
        if (!$studySet || !$this->canEdit($studySet, $me)) {
            return response()->json(['status' => false, 'message' => 'Study set not found'], 404);
        }
        $isOwner = $studySet->user_id === $me;

        $topicIds = null; // null = leave topics as they are (older apps)
        if ($request->boolean('topics_sent')) {
            $topicIds = $this->resolveTopics($request->input('topics', []), $me);
            if (is_string($topicIds)) {
                return response()->json(['status' => false, 'message' => $topicIds], 422);
            }
        }

        try {
            $oldImages = []; // files replaced or orphaned by this update

            $stats = Race::run(function () use ($request, $studySet, $topicIds, $me, $isOwner, &$oldImages) {
                $oldImages = [];

                // One save at a time, or two would both add the new cards.
                StudySet::whereKey($studySet->id)->lockForUpdate()->first(['id']);
                $studySet->refresh();

                // Who can see / edit it stays the owner's choice.
                $studySet->update($request->only($isOwner
                    ? ['title', 'description', 'visible_to', 'editable_by']
                    : ['title', 'description']));

                // Only ids that really belong to this set can be updated.
                $rows = $studySet->flashcards()->orderBy('position')->orderBy('id')
                    ->get(['id', 'term', 'definition', 'image_path']);
                $existing = $rows->pluck('image_path', 'id')->all();
                $existingIds = array_keys($existing);
                $keptIds = [];
                $created = 0;

                // Added by somebody else since this person opened the set.
                $added = $request->has('loaded_card_ids')
                    ? $rows->whereNotIn('id', $request->input('loaded_card_ids') ?? [])->keyBy('id')
                    : collect();
                [$cards, $unchanged] = $this->mergedCards($request, $existing, $added);

                foreach ($cards as $index => $card) {
                    $cardId = $card['id'] ?? null;
                    $sent = $card['image_path'] ?? null;
                    // A card keeps its own picture (even one the owner added);
                    // a new picture must be one YOU uploaded.
                    $image = ($cardId && $sent && ($existing[$cardId] ?? null) === $sent)
                        ? $sent
                        : $this->cleanImagePath($sent, $me);

                    if ($cardId && isset($unchanged[$cardId])) {
                        Flashcard::where('id', $cardId)->update(['position' => $index]);
                        $keptIds[] = $cardId;
                    } elseif ($cardId && in_array($cardId, $existingIds)) {
                        $old = $existing[$cardId] ?? null;
                        if ($old && $old !== $image) {
                            $oldImages[] = $old;
                        }

                        Flashcard::where('id', $cardId)->update([
                            'term'       => $card['term'],
                            'definition' => $card['definition'],
                            'image_path' => $image,
                            'position'   => $index,
                        ]);
                        $keptIds[] = $cardId;
                    } else {
                        Flashcard::create([
                            'study_set_id' => $studySet->id,
                            'term'         => $card['term'],
                            'definition'   => $card['definition'],
                            'image_path'   => $image,
                            'position'     => $index,
                        ]);
                        $created++;
                    }
                }

                // Removed cards (their progress and stars go with them via FKs).
                $removedIds = array_diff($existingIds, $keptIds);
                foreach ($removedIds as $rid) {
                    if (!empty($existing[$rid])) {
                        $oldImages[] = $existing[$rid];
                    }
                }
                $deleted = Flashcard::where('study_set_id', $studySet->id)
                    ->whereIn('id', $removedIds)
                    ->delete();

                if ($topicIds !== null) {
                    $studySet->topics()->sync($topicIds);
                }

                return ['kept' => count($keptIds), 'created' => $created, 'deleted' => $deleted];
            });

            // Files go only after the DB change is committed.
            $this->deleteImages($oldImages);

            $this->note($request, 'STUDYSET_UPDATE', 'Study set updated', [
                'study_set_id'   => $studySet->id,
                'topics'         => $topicIds === null ? 'unchanged' : count($topicIds),
                'images_removed' => count($oldImages),
            ] + $stats);

            $this->checkAchievements($me, ['cards_created', 'topics_used', 'largest_set']);

            return response()->json([
                'status' => true,
                'message' => 'Study set updated successfully',
                'data'    => $this->withDetails($studySet),
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_UPDATE', $e, [], 'Failed to update study set');
        }
    }

    /**
     * The cards of an update, in order, with what others did in the meantime.
     *
     * @param  array<int, ?string>  $existing  image by card id, now in the set
     * @param  \Illuminate\Support\Collection<int, Flashcard>  $added  cards the sender hasn't seen
     * @return array{0: array[], 1: array<int, true>}  the cards; ids that keep their text and picture
     */
    private function mergedCards(Request $request, array $existing, $added): array
    {
        $untouched = array_fill_keys($request->input('unchanged_card_ids') ?? [], true);
        $keep  = array_intersect_key($untouched, $existing);
        $cards = [];

        foreach ($request->flashcards as $card) {
            $id = $card['id'] ?? null;
            if ($id && isset($untouched[$id]) && ! array_key_exists($id, $existing)) {
                continue; // removed by somebody else, and not changed here
            }
            if (! $id) {
                // Sent before, but the answer got lost: this is that card.
                $same = $added->first(fn ($a) => $a->term === $card['term'] && $a->definition === $card['definition']);
                if ($same) {
                    $card['id'] = $same->id;
                    $added->forget($same->id);
                }
            }
            $cards[] = $card;
        }

        // Nearly all removed: a set needs 2 cards, so the sent ones come back.
        if (count($cards) + $added->count() < 2) {
            $cards = $request->flashcards;
        }

        foreach ($added as $a) {
            $cards[] = ['id' => $a->id];
            $keep[$a->id] = true;
        }

        return [$cards, $keep];
    }

    /**
     * Delete the user's own study set (soft delete).
     * Card images stay, so a restored set keeps them.
     * DELETE /api/v1/study-sets/{id}
     */
    public function destroy(Request $request, $id)
    {
        try {
            $studySet = StudySet::where('user_id', $request->user()->id)->find($id);
            if (!$studySet) {
                return response()->json(['status' => false, 'message' => 'Study set not found'], 404);
            }

            $studySet->delete();

            $this->note($request, 'STUDYSET_DELETE', 'Study set deleted', [
                'study_set_id' => $studySet->id,
            ]);

            return response()->json([
                'status' => true,
                'message' => 'Study set deleted',
                'data'    => ['id' => $studySet->id],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_DELETE', $e, [], 'Failed to delete study set');
        }
    }
}
