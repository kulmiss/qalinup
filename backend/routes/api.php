<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AchievementController;
use App\Http\Controllers\Api\AiCardController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BlockController;
use App\Http\Controllers\Api\ConfigController;
use App\Http\Controllers\Api\DeviceController;
use App\Http\Controllers\Api\DeviceInfoController;
use App\Http\Controllers\Api\FeedController;
use App\Http\Controllers\Api\FlashcardBookmarkController;
use App\Http\Controllers\Api\FlashcardImageController;
use App\Http\Controllers\Api\FlashcardProgressController;
use App\Http\Controllers\Api\GameRunController;
use App\Http\Controllers\Api\MatchScoreController;
use App\Http\Controllers\Api\SpeedRoundScoreController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\OnboardingController;
use App\Http\Controllers\Api\PostController;
use App\Http\Controllers\Api\ReportController;
use App\Http\Controllers\Api\ReviewController;
use App\Http\Controllers\Api\SearchController;
use App\Http\Controllers\Api\StudyClassController;
use App\Http\Controllers\Api\SponsoredAdController;
use App\Http\Controllers\Api\SupportReportController;
use App\Http\Controllers\Api\StudySessionController;
use App\Http\Controllers\Api\StudySetBookmarkController;
use App\Http\Controllers\Api\StudySetController;
use App\Http\Controllers\Api\SubscriptionController;
use App\Http\Controllers\Api\TopicController;
use App\Http\Controllers\Api\UserController;
use App\Http\Controllers\WaafiWebhookController;


// Waafi payment webhook (server-to-server, checked by signature, no API key).
// URL: https://ilays.kulmiss.com/api/waafi/webhook
Route::post('/waafi/webhook', WaafiWebhookController::class)
    ->middleware('throttle:120,1,waafi-hook');

// Every limit needs its own name (the 3rd value, e.g. "throttle:5,1,subscribe").
// Limits without a name share ONE counter per user: checking a payment a few
// times would then also block paying again or saving a set.
Route::prefix('v1')->group(function () {

    Route::middleware(['verifyApiKey'])->group(function () {
        Route::get('/config', [ConfigController::class, 'index']);
    });

    Route::middleware(['verifyApiKey', 'checkVersion', 'maintenance'])->group(function () {
        Route::post('/auth/login', [AuthController::class, 'registerOrLogin'])
            ->middleware('throttle:30,1,login');
    });

    Route::middleware(['verifyApiKey', 'checkVersion', 'maintenance', 'auth:sanctum'])->group(function () {

        Route::post('/support/report', [SupportReportController::class, 'store'])
            ->middleware('throttle:5,1,support');


        // Auth
        Route::post('/logout', [AuthController::class, 'logout']);

        // Me
        Route::get('/user/me', [UserController::class, 'me']);
        Route::delete('/user', [UserController::class, 'destroy'])
            ->middleware('throttle:3,1,account-delete');

        // Onboarding (first sign-up walkthrough)
        Route::post('/onboarding', [OnboardingController::class, 'store'])
            ->middleware('throttle:10,1,onboarding');

        // One-time changes (rate-limited)
        Route::post('/user/phone', [UserController::class, 'updatePhone'])
            ->middleware('throttle:5,1,phone');
        Route::post('/user/name', [UserController::class, 'updateName'])
            ->middleware('throttle:5,1,name');
        Route::post('/user/avatar', [UserController::class, 'updateAvatar'])
            ->middleware('throttle:20,1,avatar');

        Route::post('/user/daily-goal', [UserController::class, 'updateDailyGoal'])
            ->middleware('throttle:20,1,daily-goal');

        // Search
        Route::get('/search', [SearchController::class, 'index']);

        // Study sets
        // 'saved' and 'recent' must come before '{id}'.
        Route::get('/study-sets/recent', [StudySetController::class, 'recent']);
        Route::get('/study-sets/saved', [StudySetBookmarkController::class, 'index']);
        Route::post('/study-sets/{id}/bookmark', [StudySetBookmarkController::class, 'store']);
        Route::delete('/study-sets/{id}/bookmark', [StudySetBookmarkController::class, 'destroy']);
        Route::get('/study-sets', [StudySetController::class, 'index']);
        Route::get('/study-sets/{id}', [StudySetController::class, 'show']);
        Route::post('/study-sets', [StudySetController::class, 'store'])
            ->middleware('throttle:20,1,set-new');
        Route::put('/study-sets/{id}', [StudySetController::class, 'update'])
            ->middleware('throttle:30,1,set-edit');
        Route::delete('/study-sets/{id}', [StudySetController::class, 'destroy']);

        // A game starts on the server, so leaderboard scores can be checked.
        Route::post('study-sets/{studySet}/game-runs', [GameRunController::class, 'store'])
            ->middleware('throttle:30,1,game-run');

        Route::get('study-sets/{studySet}/match-scores', [MatchScoreController::class, 'index']);
        Route::post('study-sets/{studySet}/match-scores', [MatchScoreController::class, 'store']);

        // Speed Round leaderboard (per round length: ?seconds=30|60|90|120)
        Route::get('study-sets/{studySet}/speed-round-scores', [SpeedRoundScoreController::class, 'index']);
        Route::post('study-sets/{studySet}/speed-round-scores', [SpeedRoundScoreController::class, 'store']);

        // Classes (teachers and students). 'join' must come before '{id}'.
        Route::get('/classes', [StudyClassController::class, 'index']);
        Route::post('/classes', [StudyClassController::class, 'store'])
            ->middleware('throttle:20,1,class-new');
        Route::post('/classes/join', [StudyClassController::class, 'join'])
            ->middleware('throttle:10,1,class-join'); // stops guessing codes
        Route::get('/classes/{id}', [StudyClassController::class, 'show']);
        Route::put('/classes/{id}', [StudyClassController::class, 'update']);
        Route::delete('/classes/{id}', [StudyClassController::class, 'destroy']);
        Route::post('/classes/{id}/leave', [StudyClassController::class, 'leave']);
        Route::post('/classes/{id}/code/reset', [StudyClassController::class, 'resetCode'])
            ->middleware('throttle:20,1,class-code');
        Route::post('/classes/{id}/sets', [StudyClassController::class, 'addSet']);
        Route::delete('/classes/{id}/sets/{setId}', [StudyClassController::class, 'removeSet']);
        Route::delete('/classes/{id}/members/{userId}', [StudyClassController::class, 'removeMember']);
        Route::get('/classes/{id}/progress', [StudyClassController::class, 'progress']);

        // Posts
        Route::get('/posts', [PostController::class, 'index']);
        Route::post('/posts', [PostController::class, 'store'])
            ->middleware('throttle:10,1,post-new');
        Route::get('/posts/{id}', [PostController::class, 'show']);
        Route::post('/posts/{id}', [PostController::class, 'update'])
            ->middleware('throttle:20,1,post-edit');
        Route::delete('/posts/{id}', [PostController::class, 'destroy']);
        Route::post('/posts/{id}/like', [PostController::class, 'like']);
        Route::delete('/posts/{id}/like', [PostController::class, 'unlike']);

        // Topics
        Route::get('/topics', [TopicController::class, 'index']);

        // Discover
        Route::get('/home', [FeedController::class, 'home']);
        Route::get('/feed', [FeedController::class, 'index']);
        Route::get('/users/{id}', [FeedController::class, 'profile']);
        Route::get('/users/{id}/sets', [FeedController::class, 'sets']);
        Route::get('/users/{id}/posts', [FeedController::class, 'posts']);

        // Blocking people
        Route::get('/blocks', [BlockController::class, 'index']);
        Route::post('/users/{id}/block', [BlockController::class, 'store'])
            ->middleware('throttle:30,1,block');
        Route::delete('/users/{id}/block', [BlockController::class, 'destroy']);

        // Moderation
        Route::post('/reports', [ReportController::class, 'store'])
            ->middleware('throttle:10,1,report');

        // Devices: push tokens + launch check-in (model, OS, app version...)
        Route::post('/devices', [DeviceController::class, 'store']);
        Route::post('/devices/remove', [DeviceController::class, 'destroy']);
        Route::post('/devices/info', [DeviceInfoController::class, 'store'])
            ->middleware('throttle:20,1,device-info');

        // Notifications
        Route::get('/notifications', [NotificationController::class, 'index']);
        Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
        Route::post('/notifications/read', [NotificationController::class, 'markRead']);

        // Achievements & study
        Route::get('/achievements', [AchievementController::class, 'index']);
        Route::post('/study-sessions', [StudySessionController::class, 'store']);

        // Smart review: cards that are due, from all your sets
        Route::get('/review', [ReviewController::class, 'index']);

        // Cards from a photo or PDF (AI). Every try costs money, also the
        // ones that don't count for the monthly limit: so a daily cap too.
        Route::get('/ai/cards', [AiCardController::class, 'show']);
        Route::post('/ai/cards', [AiCardController::class, 'store'])
            ->middleware(['throttle:10,1,ai-min', 'throttle:100,1440,ai-day']);

        // Flashcards
        Route::post('/flashcards/progress', [FlashcardProgressController::class, 'store']);
        Route::delete('/study-sets/{id}/progress', [FlashcardProgressController::class, 'reset']);
        Route::post('/flashcards/images', [FlashcardImageController::class, 'store'])
            ->middleware('throttle:60,1,card-image');
        Route::post('/flashcards/{id}/bookmark', [FlashcardBookmarkController::class, 'store']);
        Route::delete('/flashcards/{id}/bookmark', [FlashcardBookmarkController::class, 'destroy']);

        // Sponsored ads
        Route::post('ads/{ad}/impression', [SponsoredAdController::class, 'impression']);
        Route::post('ads/{ad}/click', [SponsoredAdController::class, 'click']);

        // Subscription (Ilays Plus)
        Route::get('/subscription', [SubscriptionController::class, 'status']);
        Route::get('/subscription/plans', [SubscriptionController::class, 'plans']);
        Route::get('/subscription/history', [SubscriptionController::class, 'history']);
        Route::post('/subscription/subscribe', [SubscriptionController::class, 'subscribe'])
            ->middleware('throttle:5,1,subscribe');
        Route::get('/subscription/payments/{reference}', [SubscriptionController::class, 'paymentStatus'])
            ->middleware('throttle:120,1,payment-status');
    });
});
