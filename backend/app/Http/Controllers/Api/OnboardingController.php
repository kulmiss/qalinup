<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\Topic;
use App\Models\User;
use App\Support\Race;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class OnboardingController extends Controller
{
    public const LEVELS = ['grade8', 'grade9_10', 'grade11_12', 'university', 'other'];

    /** Values sent by older app versions, saved as the new ones. */
    public const LEGACY_LEVELS = [
        'form1' => 'grade9_10',
        'form2' => 'grade9_10',
        'form3' => 'grade11_12',
        'form4' => 'grade11_12',
    ];

    public const GOALS = ['exam', 'learn', 'revise', 'teach'];

    /** Used only if the "countries" config row is missing or broken. */
    private const DEFAULT_COUNTRIES = [
        'SO' => 'Somalia', 'DJ' => 'Djibouti', 'ET' => 'Ethiopia', 'KE' => 'Kenya',
        'UG' => 'Uganda', 'TZ' => 'Tanzania', 'RW' => 'Rwanda', 'BI' => 'Burundi',
        'SS' => 'South Sudan', 'SD' => 'Sudan', 'other' => 'Another country',
    ];

    /** code => name, from the "countries" config row (edit it in Nova). */
    public static function countries(): array
    {
        $rows = rescue(fn () => Config::getJson('countries'), [], false);

        $list = collect($rows)
            ->filter(fn ($row) => is_array($row) && is_scalar($row['code'] ?? null) && $row['code'])
            ->mapWithKeys(fn ($row) => [(string) $row['code'] => (string) (is_scalar($row['name'] ?? null) ? $row['name'] : $row['code'])])
            ->all();

        return $list ?: self::DEFAULT_COUNTRIES;
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'level'       => ['required', Rule::in([...self::LEVELS, ...array_keys(self::LEGACY_LEVELS)])],
            'goal'        => ['required', Rule::in(self::GOALS)],
            // Old app versions don't send it.
            'country'     => ['nullable', Rule::in(array_keys(self::countries()))],
            // The app offers 40. One that is gone since then is left out below.
            'topic_ids'   => ['nullable', 'array', 'max:100'],
            'topic_ids.*' => ['integer'],
        ]);

        $user = $request->user();
        $level = self::LEGACY_LEVELS[$data['level']] ?? $data['level'];

        Race::run(function () use ($user, $data, $level) {
            $user->refresh();
            $user->forceFill([
                'level'        => $level,
                'goal'         => $data['goal'],
                'country'      => $data['country'] ?? $user->country,
                // First completion time is kept forever.
                'onboarded_at' => $user->onboarded_at ?? now(),
            ])->save();

            $user->interests()->sync(Topic::whereIn('id', $data['topic_ids'] ?? [])->pluck('id'));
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
            'country'      => $user->country,
            'topic_ids'    => $user->interests()->pluck('topics.id')->all(),
            'onboarded_at' => $user->onboarded_at?->toIso8601String(),
        ];
    }
}
