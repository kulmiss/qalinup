<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Support\UserLocale;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * The "Unsubscribe" link in reminder emails (welcome back, inactive).
 * The link is signed, so nobody can unsubscribe someone else.
 * GET = the link in the email, POST = Gmail's one-click button.
 * Account emails (welcome, Plus) still go out.
 */
class EmailUnsubscribeController extends Controller
{
    public function __invoke(Request $request, User $user)
    {
        if (!$user->email_opt_out_at) {
            DB::table('users')->where('id', $user->id)->update(['email_opt_out_at' => now()]);
            Log::info('[EMAIL] Unsubscribed', ['user_id' => $user->id]);
        }

        if ($request->isMethod('post')) {
            return response()->noContent();
        }

        App::setLocale(UserLocale::of($user));

        return view('emails.unsubscribed');
    }
}
