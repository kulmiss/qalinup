<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class OnboardingController extends Controller
{
    public const LEVELS = ['form1', 'form2', 'form3', 'form4', 'university', 'other'];
    public const GOALS  = ['exam', 'learn', 'revise', 'teach'];

    public function store(Request $request)
    {
        $data = $request->validate([
            'level'       => ['required', Rule::in(self::LEVELS)],
            'goal'        => ['required', Rule::in(self::GOALS)],
            'topic_ids'   => ['nullable', 'array', 'max:30'],
            'topic_ids.*' => ['integer', 'exists:topics,id'],
        ]);

        $user = $request->user();

        DB::transaction(function () use ($user, $data) {
            $user->forceFill([
                'level'        => $data['level'],
                'goal'         => $data['goal'],
                // First completion time is kept forever.
                'onboarded_at' => $user->onboarded_at ?? now(),
            ])->save();

            $user->interests()->sync($data['topic_ids'] ?? []);
        });

        return response()->json([
            'status'  => true,
            'message' => 'Onboarding saved',
            'data'    => self::payload($user->fresh()),
        ]);
    }

    /** The "onboarding" block, shared with user/me. */
    public static function payload(User $user): array
    {
        return [
            'done'         => $user->onboarded_at !== null,
            'level'        => $user->level,
            'goal'         => $user->goal,
            'topic_ids'    => $user->interests()->pluck('topics.id')->all(),
            'onboarded_at' => $user->onboarded_at?->toIso8601String(),
        ];
    }
}