<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DeviceToken;
use App\Support\ApiLogging;
use App\Support\Race;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class DeviceController extends Controller
{
    use ApiLogging;

    /** POST /api/v1/devices {token, platform} — save this phone's push token. */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'token'    => 'required|string|max:512',
            'platform' => 'nullable|in:android,ios',
        ]);
        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Invalid token'], 422);
        }

        try {
            // A phone that switches accounts moves to the new user.
            Race::run(fn () => DeviceToken::updateOrCreate(
                ['token' => $request->token],
                [
                    'user_id'      => $request->user()->id,
                    'platform'     => $request->input('platform') ?? 'android',
                    'last_seen_at' => now(),
                ],
            ));

            $this->debug($request, 'DEVICE', 'Push token saved');

            return response()->json(['status' => true]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'DEVICE', $e, [], 'Failed to save device');
        }
    }

    /** POST /api/v1/devices/remove {token} — on logout. */
    public function destroy(Request $request)
    {
        // No token (or not text): nothing to remove, same answer as before.
        $token = $request->input('token');
        if (! is_string($token) || $token === '') {
            return response()->json(['status' => true]);
        }

        try {
            DeviceToken::where('token', $token)
                ->where('user_id', $request->user()->id)
                ->delete();

            return response()->json(['status' => true]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'DEVICE', $e, [], 'Failed to remove device');
        }
    }
}