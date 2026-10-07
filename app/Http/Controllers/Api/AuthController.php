<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use App\Models\DeviceToken;
use Illuminate\Http\Request;
use App\Support\ApiLogging;

class AuthController extends Controller
{
    use ApiLogging;

    public function registerOrLogin(Request $request)
    {
        $logPrefix = '[REGISTER_OR_LOGIN] ';

        $this->debug($request, 'AUTH', $logPrefix . 'Request received', [
            'uid'   => $request->uid,
            'email' => $request->email,
        ]);

        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
            'name'  => 'required|string',
            'uid'   => 'required|string',
            'photo' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status'  => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        try {
            $responseData = DB::transaction(function () use ($request, $logPrefix) {

                $user = User::where('email', $request->email)
                    ->orWhere('uid', $request->uid)
                    ->first();

                $isNewUser = false;

                if (!$user) {
                    $user = User::create([
                        'email' => $request->email,
                        'name'  => $request->name,
                        'uid'   => $request->uid,
                        'photo' => $request->photo,
                    ]);

                    $isNewUser = true;

                    $this->note($request, 'AUTH', $logPrefix . 'New user created', [
                        'user_id' => $user->id,
                    ]);
                } else {
                    $backfill = array_filter([
                        'photo' => blank($user->photo) ? $request->photo : null,
                        'name'  => blank($user->name)  ? $request->name  : null,
                        'uid'   => blank($user->uid)   ? $request->uid   : null,
                    ]);

                    if (!empty($backfill)) {
                        $user->update($backfill);
                    }
                }

                $token = $user->createToken('auth_token')->plainTextToken;

                return [
                    'status'       => true,
                    'is_new_user'  => $isNewUser,
                    'is_returning' => !$isNewUser,
                    'user' => [
                        'name'  => $user->name,
                        'email' => $user->email,
                        'photo' => $user->photo,
                    ],
                    'token' => $token,
                ];
            });

            $this->note($request, 'AUTH', $logPrefix . 'Login successful', [
                'email'       => $responseData['user']['email'],
                'is_new_user' => $responseData['is_new_user'],
            ]);

            return response()->json($responseData);
        } catch (\Throwable $e) {
            return $this->fail(
                $request,
                'AUTH',
                $e,
                ['uid' => $request->uid, 'email' => $request->email],
                'An internal server error occurred.'
            );
        }
    }


    public function logout(Request $request)
    {
        $user = $request->user();

        // Stop push to THIS phone only; other devices stay logged in.
        if ($fcm = $request->input('fcm_token')) {
            DeviceToken::where('user_id', $user->id)
                ->where('token', $fcm)
                ->delete();
        }

        // Revoke the Sanctum token used for this request.
        $user->currentAccessToken()->delete();

        return response()->json([
            'status'  => true,
            'message' => 'Logged out',
        ]);
    }
}
