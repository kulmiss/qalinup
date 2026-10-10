<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\UserNotification;
use App\Support\ApiLogging;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    use ApiLogging;

    /** GET /api/v1/notifications?page= — newest first, 20 per page. */
    public function index(Request $request)
    {
        try {
            $page = UserNotification::where('user_id', $request->user()->id)
                ->with([
                    'actor:id,name,photo,premium_until',                         // likes: who did it
                    'post:id,body,image_path',                       // likes: which post
                    'achievement:id,key,title,icon,description',     // achievements: badge, subtitle, and key to open it
                ])
                ->latest('updated_at')
                ->paginate(20);

            return response()->json([
                'success' => true,
                'data'    => [
                    'items'    => $page->items(),
                    'has_more' => $page->hasMorePages(),
                ],
            ]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'NOTIFICATIONS', $e, [], 'Failed to load notifications');
        }
    }

    /** GET /api/v1/notifications/unread-count — for the badge. */
    public function unreadCount(Request $request)
    {
        try {
            $count = UserNotification::where('user_id', $request->user()->id)
                ->whereNull('read_at')
                ->count();

            return response()->json(['success' => true, 'data' => ['count' => $count]]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'NOTIFICATIONS', $e, [], 'Failed to count notifications');
        }
    }

    /** POST /api/v1/notifications/read — mark everything read. */
    public function markRead(Request $request)
    {
        try {
            $n = UserNotification::where('user_id', $request->user()->id)
                ->whereNull('read_at')
                ->update(['read_at' => now()]);

            $this->debug($request, 'NOTIFICATIONS', 'Marked read', ['count' => $n]);

            return response()->json(['success' => true]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'NOTIFICATIONS', $e, [], 'Failed to mark read');
        }
    }
}
