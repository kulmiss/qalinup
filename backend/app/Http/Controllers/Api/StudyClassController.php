<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\StudyClass;
use App\Models\StudySet;
use App\Models\UserBlock;
use App\Support\ApiLogging;
use App\Support\Race;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

/**
 * Classes: a teacher makes one, students join with its code, and the
 * teacher sees who studied. To everybody else a class doesn't exist (404).
 */
class StudyClassController extends Controller
{
    use ApiLogging;

    private const SCOPE = 'CLASS';

    private const WRONG_CODE = 'No class has this code. Check it with your teacher.';

    public const MAX_OWNED = 10;
    public const MAX_MEMBERS = 200;
    public const MAX_SETS = 100;

    /** People fields sent with a class. */
    private const PERSON = 'id,name,photo,premium_until';

    /** My classes: the ones I made, then the ones I joined. GET /classes */
    public function index(Request $request): JsonResponse
    {
        $me = $request->user()->id;

        $classes = StudyClass::of($me)
            ->with('owner:' . self::PERSON)
            ->withNumbers()
            ->orderByRaw('CASE WHEN owner_id = ? THEN 0 ELSE 1 END', [$me])
            ->orderByDesc('id')
            ->get();

        return $this->ok($classes->map(fn ($c) => $this->row($c, $me)));
    }

    /** POST /classes {name} */
    public function store(Request $request): JsonResponse
    {
        if ($bad = $this->badName($request)) {
            return $bad;
        }
        $user = $request->user();

        $class = Race::run(function () use ($user, $request) {
            // Two taps at once: the second waits, then sees the right count.
            DB::table('users')->where('id', $user->id)->lockForUpdate()->first(['id']);

            // Slow internet: the first try was saved, but its answer got lost
            // and the teacher taps again. That's the same class.
            $same = $user->ownedClasses()
                ->where('name', $request->input('name'))
                ->where('classes.created_at', '>=', now()->subMinutes(2))
                ->first();
            if ($same) {
                return $same;
            }

            return $user->ownedClasses()->count() >= self::MAX_OWNED
                ? null
                : StudyClass::create(['owner_id' => $user->id, 'name' => $request->input('name')]);
        });
        if (! $class) {
            return $this->no(422, 'You can have at most 10 classes.');
        }

        $this->note($request, self::SCOPE, 'Class created', ['class_id' => $class->id]);

        return $this->ok($this->fresh($class->id, $user->id), 'Class created', 201);
    }

    /** One class with its sets. GET /classes/{id} */
    public function show(Request $request, $id): JsonResponse
    {
        $me = $request->user()->id;
        if (! $class = $this->mine($me, $id)) {
            return $this->missing();
        }

        // Sets turned off in Nova: hidden here like everywhere else.
        $sets = Config::getBool('sets_enabled', true)
            ? $class->openSets()
                ->with('user:' . self::PERSON)
                ->withCount('flashcards')
                ->withCount(StudySet::progressCounts($me))
                ->orderByDesc('class_sets.id')
                ->get()
            : collect();

        return $this->ok($this->fresh($class->id, $me) + [
            'sets' => $sets->map(fn (StudySet $s) => $s->makeHidden('pivot')->toArray() + ['is_mine' => $s->user_id === $me]),
        ]);
    }

    /** PUT /classes/{id} {name} */
    public function update(Request $request, $id): JsonResponse
    {
        $me = $request->user()->id;
        if (! $class = $this->owned($me, $id)) {
            return $this->missing();
        }
        if ($bad = $this->badName($request)) {
            return $bad;
        }
        $class->update(['name' => $request->input('name')]);

        return $this->ok($this->fresh($class->id, $me), 'Class updated');
    }

    /** DELETE /classes/{id} */
    public function destroy(Request $request, $id): JsonResponse
    {
        if (! $class = $this->owned($request->user()->id, $id)) {
            return $this->missing();
        }
        $class->delete();
        $this->note($request, self::SCOPE, 'Class deleted', ['class_id' => $class->id]);

        return $this->ok(['id' => $class->id], 'Class deleted');
    }

    /** POST /classes/join {code} */
    public function join(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), ['code' => 'required|string|max:32'], [
            'code.*' => 'Enter the class code.',
        ]);
        if ($validator->fails()) {
            return $this->no(422, $validator->errors()->first(), ['errors' => $validator->errors()]);
        }

        $me = $request->user()->id;
        $code = StudyClass::cleanCode($request->input('code'));

        [$status, $result] = Race::run(function () use ($code, $me) {
            // Locked, so two people can't both take the last place.
            $class = StudyClass::where('join_code', $code)->lockForUpdate()->first();

            return match (true) {
                ! $class => [404, self::WRONG_CODE],
                $class->owner_id === $me => [422, 'This is your own class.'],
                $class->members()->where('users.id', $me)->exists() => [200, $class->id],
                // Across a block nobody joins. Only the one who blocked is told why.
                UserBlock::where(['blocker_id' => $me, 'blocked_id' => $class->owner_id])->exists()
                    => [422, 'You blocked this teacher. Unblock them in Settings to join.'],
                UserBlock::between($me, $class->owner_id) => [404, self::WRONG_CODE],
                $class->members()->count() >= self::MAX_MEMBERS => [422, 'This class is full.'],
                default => [201, $this->addMember($class->id, $me)],
            };
        });
        if (is_string($result)) {
            return $this->no($status, $result);
        }

        if ($status === 201) {
            $this->note($request, self::SCOPE, 'Class joined', ['class_id' => $result]);
        }

        return $this->ok($this->fresh($result, $me), $status === 201 ? 'You joined the class' : 'You are already in this class', $status);
    }

    private function addMember(int $classId, int $userId): int
    {
        DB::table('class_members')->insertOrIgnore([
            'class_id' => $classId, 'user_id' => $userId, 'joined_at' => now(),
        ]);

        return $classId;
    }

    /** POST /classes/{id}/leave */
    public function leave(Request $request, $id): JsonResponse
    {
        $me = $request->user()->id;
        if (! $class = $this->mine($me, $id)) {
            return $this->missing();
        }
        if ($class->owner_id === $me) {
            return $this->no(422, "You can't leave your own class. Delete it instead.");
        }
        $class->members()->detach($me);

        return $this->ok(['id' => $class->id], 'You left the class');
    }

    /** New code; the old one stops working. POST /classes/{id}/code/reset */
    public function resetCode(Request $request, $id): JsonResponse
    {
        $me = $request->user()->id;
        if (! $class = $this->owned($me, $id)) {
            return $this->missing();
        }
        $class->update(['join_code' => StudyClass::newCode()]);
        $this->note($request, self::SCOPE, 'Class code changed', ['class_id' => $class->id]);

        return $this->ok($this->fresh($class->id, $me), 'New class code');
    }

    /** POST /classes/{id}/sets {study_set_id} */
    public function addSet(Request $request, $id): JsonResponse
    {
        $me = $request->user()->id;
        if (! $class = $this->owned($me, $id)) {
            return $this->missing();
        }
        $validator = Validator::make($request->all(), ['study_set_id' => 'required|integer|min:1']);
        if ($validator->fails()) {
            return $this->no(422, $validator->errors()->first(), ['errors' => $validator->errors()]);
        }

        // Mine, or one I can open. Not someone's private set that I only
        // see as a member of their class: that isn't mine to share.
        $set = StudySet::openableBy($me)->find((int) $request->input('study_set_id'));
        if (! $set || ($set->user_id !== $me && $set->visible_to === 'just_me')) {
            return $this->no(404, 'Study set not found');
        }

        $added = Race::run(function () use ($class, $set, $me) {
            StudyClass::whereKey($class->id)->lockForUpdate()->first(['id']);
            if ($class->sets()->whereKey($set->id)->exists()) {
                return true;
            }
            // Counts every row, so sets that are hidden now can't come back
            // later and go over the limit.
            if (DB::table('class_sets')->where('class_id', $class->id)->count() >= self::MAX_SETS) {
                return false;
            }
            DB::table('class_sets')->insertOrIgnore([
                'class_id' => $class->id, 'study_set_id' => $set->id, 'added_by' => $me, 'created_at' => now(),
            ]);

            return true;
        });
        if (! $added) {
            return $this->no(422, 'A class can have at most 100 sets.');
        }

        return $this->ok($this->fresh($class->id, $me), 'Set added to the class');
    }

    /** DELETE /classes/{id}/sets/{setId} (fine when it's already gone) */
    public function removeSet(Request $request, $id, $setId): JsonResponse
    {
        $me = $request->user()->id;
        if (! $class = $this->owned($me, $id)) {
            return $this->missing();
        }
        DB::table('class_sets')->where(['class_id' => $class->id, 'study_set_id' => (int) $setId])->delete();

        return $this->ok($this->fresh($class->id, $me), 'Set removed from the class');
    }

    /** DELETE /classes/{id}/members/{userId} (fine when already gone) */
    public function removeMember(Request $request, $id, $userId): JsonResponse
    {
        $me = $request->user()->id;
        if (! $class = $this->owned($me, $id)) {
            return $this->missing();
        }
        $class->members()->detach((int) $userId);

        return $this->ok($this->fresh($class->id, $me), 'Student removed');
    }

    /**
     * Who studied what. Owner only. GET /classes/{id}/progress
     *
     * members[] is everybody (also who never studied), by name. Their
     * sets[] only has the sets they studied.
     */
    public function progress(Request $request, $id): JsonResponse
    {
        if (! $class = $this->owned($request->user()->id, $id)) {
            return $this->missing();
        }

        $sets = $class->openSets()->withCount('flashcards')->orderByDesc('class_sets.id')->get();
        $members = $class->members()->orderBy('users.name')->orderBy('users.id')
            ->get(['users.id', 'users.name', 'users.photo', 'users.premium_until']);
        $setIds = $sets->pluck('id');

        // Members through a subquery: 200 ids don't have to go back and forth.
        $inClass = fn ($q) => $q->select('user_id')->from('class_members')->where('class_id', $class->id);

        $sessions = DB::table('study_sessions')
            ->whereIn('study_set_id', $setIds)
            ->whereIn('user_id', $inClass)
            ->groupBy('user_id', 'study_set_id')
            ->get(['user_id', 'study_set_id', DB::raw('COUNT(*) as sessions'),
                DB::raw('SUM(cards_count) as cards'), DB::raw('MAX(created_at) as last_at')]);

        $cards = DB::table('flashcard_progress as p')
            ->join('flashcards as f', 'f.id', '=', 'p.flashcard_id')
            ->whereIn('f.study_set_id', $setIds)
            ->whereIn('p.user_id', $inClass)
            ->groupBy('p.user_id', 'f.study_set_id')
            ->get(['p.user_id', 'f.study_set_id',
                DB::raw("SUM(CASE WHEN p.status = 'mastered' THEN 1 ELSE 0 END) as mastered"),
                DB::raw("SUM(CASE WHEN p.status = 'learning' THEN 1 ELSE 0 END) as learning"),
                DB::raw('MAX(p.updated_at) as last_at')]);

        $rows = [];
        foreach ($sessions as $s) {
            $rows[$s->user_id][$s->study_set_id] = [
                'sessions' => (int) $s->sessions, 'cards_studied' => (int) $s->cards, 'last' => $s->last_at,
            ];
        }
        foreach ($cards as $c) {
            $row = $rows[$c->user_id][$c->study_set_id] ?? ['sessions' => 0, 'cards_studied' => 0, 'last' => null];
            $rows[$c->user_id][$c->study_set_id] = [
                'mastered' => (int) $c->mastered,
                'learning' => (int) $c->learning,
                'last'     => max($row['last'], $c->last_at),
            ] + $row;
        }

        return $this->ok([
            'sets' => $sets->map(fn (StudySet $s) => [
                'id' => $s->id, 'title' => $s->title, 'cards_count' => (int) $s->flashcards_count,
            ]),
            'members' => $members->map(fn ($m) => [
                'id'         => $m->id,
                'name'       => $m->name,
                'photo'      => $m->photo,
                'is_premium' => $m->is_premium,
                'joined_at'  => $this->time($m->pivot->joined_at),
                'sets'       => $sets->filter(fn ($s) => isset($rows[$m->id][$s->id]))
                    ->map(fn ($s) => [
                        'study_set_id'    => $s->id,
                        'sessions'        => $rows[$m->id][$s->id]['sessions'],
                        'cards_studied'   => $rows[$m->id][$s->id]['cards_studied'],
                        'mastered'        => $rows[$m->id][$s->id]['mastered'] ?? 0,
                        'learning'        => $rows[$m->id][$s->id]['learning'] ?? 0,
                        'last_studied_at' => $this->time($rows[$m->id][$s->id]['last']),
                    ])->values(),
            ]),
        ]);
    }

    // ------------------------------------------------------------- helpers

    /** The class, when I own it or joined it. */
    private function mine(int $me, $id): ?StudyClass
    {
        return StudyClass::of($me)->find((int) $id);
    }

    private function owned(int $me, $id): ?StudyClass
    {
        return StudyClass::where('owner_id', $me)->find((int) $id);
    }

    private function fresh(int $id, int $me): array
    {
        return $this->row(StudyClass::with('owner:' . self::PERSON)->withNumbers()->findOrFail($id), $me);
    }

    /** What the app gets. The code is for the owner's eyes only. */
    private function row(StudyClass $class, int $me): array
    {
        $isOwner = $class->owner_id === $me;

        return [
            'id'            => $class->id,
            'name'          => $class->name,
            'role'          => $isOwner ? 'owner' : 'member',
            'owner'         => $class->owner,
            'members_count' => (int) $class->members_count,
            'sets_count'    => (int) $class->sets_count,
            'created_at'    => $class->created_at?->toIso8601ZuluString(),
        ] + ($isOwner ? ['join_code' => $class->join_code, 'join_url' => $class->joinUrl()] : []);
    }

    private function badName(Request $request): ?JsonResponse
    {
        $validator = Validator::make($request->all(), ['name' => 'required|string|max:60'], [
            'name.required' => 'Give the class a name.',
            'name.string'   => 'Give the class a name.',
            'name.max'      => 'The name can have at most 60 letters.',
        ]);

        return $validator->fails()
            ? $this->no(422, $validator->errors()->first(), ['errors' => $validator->errors()])
            : null;
    }

    private function time(?string $at): ?string
    {
        return $at ? Carbon::parse($at)->toIso8601ZuluString() : null;
    }

    private function ok(mixed $data, ?string $message = null, int $status = 200): JsonResponse
    {
        return response()->json(['status' => true] + ($message ? ['message' => $message] : []) + ['data' => $data], $status);
    }

    private function no(int $status, string $message, array $extra = []): JsonResponse
    {
        return response()->json(['status' => false, 'message' => $message] + $extra, $status);
    }

    private function missing(): JsonResponse
    {
        return $this->no(404, 'Class not found');
    }
}
