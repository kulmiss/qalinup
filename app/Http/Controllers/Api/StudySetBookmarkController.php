<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\StudySet;
use App\Models\StudySetBookmark;
use App\Support\ApiLogging;
use Illuminate\Http\Request;

class StudySetBookmarkController extends Controller
{
    use ApiLogging;

    /** Author fields sent with every set. */
    private const AUTHOR = 'user:id,name,photo,premium_until';

    /**
     * Your saved sets, most recently saved first.
     * GET /api/v1/study-sets/saved?per_page=
     */
    public function index(Request $request)
    {
        try {
            $me = $request->user()->id;
            $perPage = max(1, min((int) $request->query('per_page', 20), 50));

            $sets = StudySet::query()
                ->join('study_set_bookmarks as b', 'b.study_set_id', '=', 'study_sets.id')
                ->where('b.user_id', $me)
                // Hide sets that went private since you saved them.
                ->where(fn ($q) => $q->where('study_sets.visible_to', '!=', 'just_me')
                    ->orWhere('study_sets.user_id', $me))
                ->select('study_sets.*')
                ->withCount('flashcards')
                ->with(self::AUTHOR)
                ->orderByDesc('b.created_at')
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
            return $this->fail($request, 'SET_BOOKMARK', $e, [], 'Failed to load saved sets');
        }
    }

    /** POST /api/v1/study-sets/{id}/bookmark — save (idempotent). */
    public function store(Request $request, $id)
    {
        return $this->set($request, (int) $id, true);
    }

    /** DELETE /api/v1/study-sets/{id}/bookmark — unsave (idempotent). */
    public function destroy(Request $request, $id)
    {
        return $this->set($request, (int) $id, false);
    }

    private function set(Request $request, int $id, bool $save)
    {
        try {
            $me = $request->user()->id;

            // Only sets you can see.
            $set = StudySet::where(fn ($q) => $q->where('visible_to', '!=', 'just_me')
                ->orWhere('user_id', $me))
                ->find($id);

            if (!$set) {
                return response()->json(['success' => false, 'message' => 'Study set not found'], 404);
            }

            if ($save) {
                StudySetBookmark::firstOrCreate(['user_id' => $me, 'study_set_id' => $set->id]);
            } else {
                StudySetBookmark::where('user_id', $me)->where('study_set_id', $set->id)->delete();
            }

            $this->debug($request, 'SET_BOOKMARK', $save ? 'Set saved' : 'Set unsaved', [
                'study_set_id' => $set->id,
            ]);

            return response()->json(['success' => true, 'data' => ['saved' => $save]]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'SET_BOOKMARK', $e, [], 'Failed to update saved set');
        }
    }
}