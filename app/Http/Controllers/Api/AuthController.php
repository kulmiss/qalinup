<?php

namespace App\Http\Controllers\Api;

use App\Services\EmailService;
use App\Support\UserLocale;
use App\Http\Controllers\Controller;
use App\Models\Config;
use App\Models\DeviceToken;
use App\Models\User;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Throwable;

class AuthController extends Controller
{
    use ApiLogging;

    /**
     * POST /auth/login  { id_token }
     *
     * The app signs in with Google through Firebase and sends the Firebase
     * ID token. Who the user is (uid, email, name, photo) comes ONLY from
     * that verified token, never from the request body, so nobody can log
     * in as someone else by sending their email.
     */
    public function registerOrLogin(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'id_token' => 'nullable|string|max:4096',
            'email'    => 'nullable|email',
            'name'     => 'nullable|string|max:255',
            'uid'      => 'nullable|string|max:128',
            'photo'    => 'nullable|string|max:2048',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status'  => false,
                'message' => 'Validation failed',
                'errors'  => $validator->errors(),
            ], 422);
        }

        // 200 + status:false (not 401) so the app shows this message on the
        // login screen instead of its generic "session expired" handling.
        $identity = $this->identity($request);
        if (is_string($identity)) {
            return response()->json([
                'status'  => false,
                'message' => $identity,
            ]);
        }

        try {
            $responseData = DB::transaction(function () use ($request, $identity) {
                // Same Google account = same uid. Email only as a fallback for
                // accounts created before uids were stored.
                $user = User::where('uid', $identity['uid'])->first()
                    ?? User::where('email', $identity['email'])->first();

                $isNewUser = false;

                if (!$user) {
                    $user = User::create([
                        'email' => $identity['email'],
                        'name'  => $identity['name'],
                        'uid'   => $identity['uid'],
                        'photo' => $identity['photo'],
                    ]);

                    $isNewUser = true;

                    $this->note($request, 'AUTH', 'New user created', ['user_id' => $user->id]);
                } else {
                    $backfill = array_filter([
                        'photo' => blank($user->photo) ? $identity['photo'] : null,
                        'name'  => blank($user->name) ? $identity['name'] : null,
                        'uid'   => blank($user->uid) ? $identity['uid'] : null,
                    ]);

                    if (!empty($backfill)) {
                        $user->update($backfill);
                    }
                }

                // Language picked in the app: pushes are sent in it.
                if ($locale = UserLocale::normalize($request->header('X-App-Locale'))) {
                    $user->forceFill(['locale' => $locale])->save();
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

            // New account: welcome email, after the answer is sent (login stays fast).
            if ($responseData['is_new_user'] && ($newUser = User::where('email', $responseData['user']['email'])->first())) {
                dispatch(fn () => app(EmailService::class)->welcome($newUser))->afterResponse();
            }

            $this->note($request, 'AUTH', 'Login successful', [
                'is_new_user' => $responseData['is_new_user'],
                'verified'    => $identity['verified'],
            ]);

            return response()->json($responseData);
        } catch (Throwable $e) {
            return $this->fail($request, 'AUTH', $e, [], 'An internal server error occurred.');
        }
    }

    /**
     * Who is logging in: from the verified Firebase ID token.
     * Returns an error message (string) when the login must be refused.
     */
    private function identity(Request $request): array|string
    {
        $idToken = (string) $request->input('id_token', '');

        if ($idToken !== '') {
            try {
                $verified = Firebase::auth()->verifyIdToken($idToken, false, 60);
                $claims   = $verified->claims();

                $uid   = (string) $claims->get('sub');
                $email = (string) $claims->get('email', '');

                if ($uid === '' || $email === '' || $claims->get('email_verified') === false) {
                    return 'Your Google account has no verified email.';
                }

                $name = trim((string) $claims->get('name', '')) ?: trim((string) $request->input('name', ''));

                return [
                    'uid'      => $uid,
                    'email'    => strtolower($email),
                    'name'     => $name !== '' ? mb_substr($name, 0, 255) : strtok($email, '@'),
                    'photo'    => $this->safePhoto($claims->get('picture')),
                    'verified' => true,
                ];
            } catch (Throwable $e) {
                $this->warn($request, 'AUTH', 'Invalid ID token', ['error' => $e->getMessage()]);

                return 'Sign-in failed. Please try again.';
            }
        }

        // Old app versions send only uid/email. Refused unless turned on in
        // Nova (configs: auth_allow_legacy_login = 1) for a short transition.
        if (!Config::getBool('auth_allow_legacy_login', false)) {
            $this->warn($request, 'AUTH', 'Login without ID token refused');

            return 'Please update the app to sign in.';
        }

        $email = strtolower(trim((string) $request->input('email', '')));
        $uid   = trim((string) $request->input('uid', ''));
        if ($email === '' || $uid === '') {
            return 'Sign-in failed. Please try again.';
        }

        return [
            'uid'      => $uid,
            'email'    => $email,
            'name'     => trim((string) $request->input('name', '')) ?: strtok($email, '@'),
            'photo'    => $this->safePhoto($request->input('photo')),
            'verified' => false,
        ];
    }

    /** Only https profile pictures are kept (no local or internal URLs). */
    private function safePhoto(mixed $photo): ?string
    {
        $photo = is_string($photo) ? trim($photo) : '';

        return str_starts_with($photo, 'https://') && strlen($photo) <= 2048 ? $photo : null;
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
