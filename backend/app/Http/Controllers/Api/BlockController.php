<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\UserBlock;
use App\Support\ApiLogging;
use App\Support\Race;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

/** Block and unblock people. What a block hides: see UserBlock. */
class BlockController extends Controller
{
    use ApiLogging;

    /** People you blocked, newest first. GET /api/v1/blocks */
    public function index(Request $request)
    {
        try {
            $people = User::query()
                ->join('user_blocks', 'user_blocks.blocked_id', '=', 'users.id')
                ->where('user_blocks.blocker_id', $request->user()->id)
                ->orderByDesc('user_blocks.created_at')
                ->orderByDesc('user_blocks.id')
                ->get(['users.id', 'users.name', 'users.photo', 'users.premium_until', 'user_blocks.created_at as blocked_at']);

            return response()->json([
                'status' => true,
                'data'    => $people->map(fn (User $u) => [
                    'blocked_at' => Carbon::parse($u->blocked_at)->toIso8601ZuluString(),
                ] + $u->toArray()),
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'BLOCK', $e, [], 'Failed to load blocked people');
        }
    }

    /** POST /api/v1/users/{id}/block (fine when already blocked) */
    public function store(Request $request, $id)
    {
        try {
            $me = $request->user()->id;
            if ($me === (int) $id) {
                return response()->json(['status' => false, 'message' => "You can't block yourself."], 422);
            }

            // Hidden users (admins) don't exist for anyone else. Someone who
            // blocked you does: you may block them back.
            $user = User::visibleToPublic()->find((int) $id);
            if (!$user) {
                return response()->json(['status' => false, 'message' => 'User not found'], 404);
            }

            Race::run(fn () => UserBlock::firstOrCreate(['blocker_id' => $me, 'blocked_id' => $user->id]));
            $this->note($request, 'BLOCK', 'User blocked', ['blocked_id' => $user->id]);

            // Never says whether the other one blocked you too.
            return response()->json([
                'status' => true,
                'message' => 'User blocked',
                'data'    => ['id' => $user->id, 'blocked' => true],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'BLOCK', $e, [], 'Failed to block');
        }
    }

    /** DELETE /api/v1/users/{id}/block (fine when not blocked) */
    public function destroy(Request $request, $id)
    {
        try {
            UserBlock::where(['blocker_id' => $request->user()->id, 'blocked_id' => (int) $id])->delete();
            $this->note($request, 'BLOCK', 'User unblocked', ['blocked_id' => (int) $id]);

            return response()->json([
                'status' => true,
                'message' => 'User unblocked',
                'data'    => ['id' => (int) $id, 'blocked' => false],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'BLOCK', $e, [], 'Failed to unblock');
        }
    }
}
