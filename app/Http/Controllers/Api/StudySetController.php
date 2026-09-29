<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Flashcard;
use App\Models\StudySet;
use App\Support\ApiLogging;
use App\Support\ResolvesAppConfig;
use App\Support\ResolvesTopics;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class StudySetController extends Controller
{
    use ApiLogging, ResolvesAppConfig, ResolvesTopics;

    /** Author fields sent with every set. */
    private const AUTHOR = 'user:id,name,photo';

    private const SET_RULES = [
        'title'                   => 'required|string|max:255',
        'description'             => 'nullable|string',
        'visible_to'              => 'required|in:everyone,just_me,people_with_link',
        'editable_by'             => 'required|in:just_me,people_with_permission',
        'flashcards'              => 'required|array|min:2',
        'flashcards.*.term'       => 'required|string|max:255',
        'flashcards.*.definition' => 'required|string',
    ];

    private function withDetails(StudySet $set): StudySet
    {
        return $set->fresh()
            ->load(['flashcards', self::AUTHOR, 'topics'])
            ->loadCount('flashcards');
    }

    /**
     * List the authenticated user's study sets.
     * GET /api/v1/study-sets?search=&per_page=
     */
    public function index(Request $request)
    {
        try {
            $perPage = min((int) $request->query('per_page', 20), 50);

            $sets = StudySet::query()
                ->where('user_id', $request->user()->id)
                ->when($request->query('search'), function ($q, $search) {
                    $q->where('title', 'like', '%' . addcslashes($search, '%_\\') . '%');
                })
                ->withCount('flashcards')
                ->with(self::AUTHOR)
                ->latest()
                ->paginate($perPage);

            return response()->json([
                'success' => true,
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
     * One study set with its cards.
     * GET /api/v1/study-sets/{id}
     */
    public function show(Request $request, $id)
    {
        try {
            $set = StudySet::with(['flashcards', self::AUTHOR])
                ->withCount('flashcards')
                ->find($id);

            // Private sets are invisible to anyone but the owner.
            if (!$set || ($set->visible_to === 'just_me'
                && $set->user_id !== $request->user()->id)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Study set not found',
                ], 404);
            }

            return response()->json([
                'success' => true,
                'data'    => $set,
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_SHOW', $e, [], 'Failed to load study set');
        }
    }

    /**
     * Create a study set with flashcards and topics.
     * POST /api/v1/study-sets  JSON: …set fields, flashcards[], topics[]?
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
                'success' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $me = $request->user()->id;

        $topicIds = $this->resolveTopics($request->input('topics', []), $me);
        if (is_string($topicIds)) {
            return response()->json(['success' => false, 'message' => $topicIds], 422);
        }

        try {
            $studySet = DB::transaction(function () use ($request, $me, $topicIds) {
                $studySet = StudySet::create([
                    'user_id'     => $me,
                    'title'       => $request->title,
                    'description' => $request->description,
                    'visible_to'  => $request->visible_to,
                    'editable_by' => $request->editable_by,
                ]);

                foreach ($request->flashcards as $index => $card) {
                    Flashcard::create([
                        'study_set_id' => $studySet->id,
                        'term'         => $card['term'],
                        'definition'   => $card['definition'],
                        'position'     => $index,
                    ]);
                }

                $studySet->topics()->sync($topicIds);

                return $studySet;
            });

            $this->note($request, 'STUDYSET_STORE', 'Study set created', [
                'study_set_id' => $studySet->id,
                'cards'        => count($request->flashcards),
                'topics'       => count($topicIds),
            ]);

            return response()->json([
                'success' => true,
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
     * and cards missing from the list are deleted.
     */
    public function update(Request $request, $id)
    {
        [$topicRules, $topicMessages] = $this->topicRules();

        $validator = Validator::make(
            $request->all(),
            self::SET_RULES + ['flashcards.*.id' => 'nullable|integer'] + $topicRules,
            $topicMessages,
        );

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $me = $request->user()->id;

        // Owner-only: someone else's set looks like it doesn't exist.
        $studySet = StudySet::where('user_id', $me)->find($id);
        if (!$studySet) {
            return response()->json(['success' => false, 'message' => 'Study set not found'], 404);
        }

        $topicIds = null; // null = leave topics as they are (older apps)
        if ($request->boolean('topics_sent')) {
            $topicIds = $this->resolveTopics($request->input('topics', []), $me);
            if (is_string($topicIds)) {
                return response()->json(['success' => false, 'message' => $topicIds], 422);
            }
        }

        try {
            $stats = DB::transaction(function () use ($request, $studySet, $topicIds) {
                $studySet->update($request->only([
                    'title',
                    'description',
                    'visible_to',
                    'editable_by',
                ]));

                // Only ids that really belong to this set can be updated.
                $existingIds = $studySet->flashcards()->pluck('id')->all();
                $keptIds = [];
                $created = 0;

                foreach ($request->flashcards as $index => $card) {
                    $cardId = $card['id'] ?? null;

                    if ($cardId && in_array($cardId, $existingIds)) {
                        Flashcard::where('id', $cardId)->update([
                            'term'       => $card['term'],
                            'definition' => $card['definition'],
                            'position'   => $index,
                        ]);
                        $keptIds[] = $cardId;
                    } else {
                        Flashcard::create([
                            'study_set_id' => $studySet->id,
                            'term'         => $card['term'],
                            'definition'   => $card['definition'],
                            'position'     => $index,
                        ]);
                        $created++;
                    }
                }

                $deleted = Flashcard::where('study_set_id', $studySet->id)
                    ->whereIn('id', array_diff($existingIds, $keptIds))
                    ->delete();

                if ($topicIds !== null) {
                    $studySet->topics()->sync($topicIds);
                }

                return ['kept' => count($keptIds), 'created' => $created, 'deleted' => $deleted];
            });

            $this->note($request, 'STUDYSET_UPDATE', 'Study set updated', [
                'study_set_id' => $studySet->id,
                'topics'       => $topicIds === null ? 'unchanged' : count($topicIds),
            ] + $stats);

            return response()->json([
                'success' => true,
                'message' => 'Study set updated successfully',
                'data'    => $this->withDetails($studySet),
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_UPDATE', $e, [], 'Failed to update study set');
        }
    }

    /**
     * Delete the user's own study set (soft delete).
     * DELETE /api/v1/study-sets/{id}
     */
    public function destroy(Request $request, $id)
    {
        try {
            $studySet = StudySet::where('user_id', $request->user()->id)->find($id);
            if (!$studySet) {
                return response()->json(['success' => false, 'message' => 'Study set not found'], 404);
            }

            $studySet->delete();

            $this->note($request, 'STUDYSET_DELETE', 'Study set deleted', [
                'study_set_id' => $studySet->id,
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Study set deleted',
                'data'    => ['id' => $studySet->id],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_DELETE', $e, [], 'Failed to delete study set');
        }
    }
}
