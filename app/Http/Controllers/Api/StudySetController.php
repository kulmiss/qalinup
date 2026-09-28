<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\StudySet;
use App\Models\Flashcard;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class StudySetController extends Controller
{
    use ApiLogging;

    /** Author fields sent with every set. */
    private const AUTHOR = 'user:id,name';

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
                    $q->where('title', 'like', "%{$search}%");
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
     * Create a study set with flashcards.
     * POST /api/v1/study-sets
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'title'                   => 'required|string|max:255',
            'description'             => 'nullable|string',
            'visible_to'              => 'required|in:everyone,just_me,people_with_link',
            'editable_by'             => 'required|in:just_me,people_with_permission',
            'flashcards'              => 'required|array|min:2',
            'flashcards.*.term'       => 'required|string|max:255',
            'flashcards.*.definition' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        try {
            $studySet = DB::transaction(function () use ($request) {
                $studySet = StudySet::create([
                    'user_id'     => $request->user()->id,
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

                return $studySet;
            });

            $this->note($request, 'STUDYSET_STORE', 'Study set created', [
                'study_set_id' => $studySet->id,
                'cards'        => count($request->flashcards),
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Study set created successfully',
                // Same shape as index/show so the app can use it directly.
                'data'    => $studySet->load(['flashcards', self::AUTHOR])
                    ->loadCount('flashcards'),
            ], 201);
        } catch (\Throwable $e) {
            return $this->fail($request, 'STUDYSET_STORE', $e, [], 'Failed to create study set');
        }
    }

    /**
     * Update the user's own study set and sync its flashcards.
     * PUT /api/v1/study-sets/{id}  — JSON, same shape as store().
     * Cards with an `id` are updated, cards without one are created,
     * and cards missing from the list are deleted.
     */
    public function update(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'title'                   => 'required|string|max:255',
            'description'             => 'nullable|string',
            'visible_to'              => 'required|in:everyone,just_me,people_with_link',
            'editable_by'             => 'required|in:just_me,people_with_permission',
            'flashcards'              => 'required|array|min:2',
            'flashcards.*.id'         => 'nullable|integer',
            'flashcards.*.term'       => 'required|string|max:255',
            'flashcards.*.definition' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        // Owner-only: someone else's set looks like it doesn't exist.
        $studySet = StudySet::where('user_id', $request->user()->id)->find($id);
        if (!$studySet) {
            return response()->json(['success' => false, 'message' => 'Study set not found'], 404);
        }

        try {
            $stats = DB::transaction(function () use ($request, $studySet) {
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

                return ['kept' => count($keptIds), 'created' => $created, 'deleted' => $deleted];
            });

            $this->note($request, 'STUDYSET_UPDATE', 'Study set updated', [
                'study_set_id' => $studySet->id,
            ] + $stats);

            return response()->json([
                'success' => true,
                'message' => 'Study set updated successfully',
                'data'    => $studySet->fresh()
                    ->load(['flashcards', self::AUTHOR])
                    ->loadCount('flashcards'),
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
