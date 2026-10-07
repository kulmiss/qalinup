<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\SubscriptionService;
use Illuminate\Http\Request;
use App\Http\Controllers\Api\OnboardingController;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    public function __construct(private SubscriptionService $subscriptions) {}

    public function me(Request $request)
    {
        $user = $request->user();

        return response()->json([
            'status' => true,
            'message' => 'User profile fetched successfully',
            'data' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'uid' => $user->uid,
                'photo' => $user->photo,
                'phone' => $user->phone,
                'description' => $user->description,
                'status' => $user->status,
                'created_at' => $user->created_at,
                'can_change_name' => $user->canChangeName(),
                'subscription' => $this->subscriptions->status($user),
                'onboarding' => OnboardingController::payload($user),
            ],
        ]);
    }

    // POST /user/name  { name }   (only once)
    public function updateName(Request $request)
    {
        $user = $request->user();

        if (! $user->canChangeName()) {
            return response()->json([
                'status' => false,
                'message' => "You've already changed your name once. It can't be changed again.",
            ]);
        }

        // Trim and collapse double spaces.
        $name = trim(preg_replace('/\s+/', ' ', (string) $request->input('name')));

        $validator = validator(['name' => $name], [
            'name' => ['required', 'string', 'min:2', 'max:40', "regex:/^[\pL\s'.-]+$/u"],
        ], [
            'name.required' => 'Enter your name.',
            'name.min' => 'Your name is too short.',
            'name.max' => 'Your name is too long (40 characters max).',
            'name.regex' => 'Use letters only.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
            ]);
        }

        if ($name === $user->name) {
            return response()->json([
                'status' => false,
                'message' => 'This is already your name.',
            ]);
        }

        $user->forceFill([
            'name' => $name,
            'name_changed_at' => now(),
        ])->save();

        return response()->json([
            'status' => true,
            'message' => 'Name updated',
            'data' => [
                'name' => $user->name,
                'can_change_name' => false,
            ],
        ]);
    }

    // POST /user/phone  { phone }   (only once; can't be changed after)
    public function updatePhone(Request $request)
    {
        $user = $request->user();

        // Already set: locked forever.
        if ($user->phone) {
            if ($request->phone === $user->phone) {
                return response()->json([
                    'status' => true,
                    'message' => 'Phone number saved',
                    'data' => ['phone' => $user->phone],
                ]);
            }

            return response()->json([
                'status' => false,
                'message' => "Your account is already linked to a phone number. It can't be changed.",
            ]);
        }

        $validator = validator($request->all(), [
            'phone' => [
                'required',
                'regex:/^[679]\d{8}$/', // 615123456
                Rule::unique('users', 'phone'),
            ],
        ], [
            'phone.required' => 'Enter your phone number.',
            'phone.regex' => 'Enter a valid number, e.g. 61xxxxxxx.',
            'phone.unique' => 'This phone number is already used by another account.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => $validator->errors()->first(),
            ]);
        }

        $user->forceFill(['phone' => $request->phone])->save();

        return response()->json([
            'status' => true,
            'message' => 'Phone number saved',
            'data' => ['phone' => $user->phone],
        ]);
    }
}
