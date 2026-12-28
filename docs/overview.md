# Overview

```
 Phone app (Flutter)  ──HTTPS──▶  Backend API (Laravel)  ──▶  MySQL database
        │                              │
        │                              ├─▶ Waafi (mobile money payments, webhook back)
        │                              ├─▶ Firebase (checks Google sign-in, sends push)
        │                              └─▶ Email (reminders, "we miss you")
        │
        └─▶ Firebase (Google sign-in, push, crash reports), AdMob ads

 Admin (you, in a browser) ──▶  Nova admin panel (/admin, part of the backend)
```

## The app (`app/`)

Flutter, Android first (iOS code exists but isn't released). Version in `app/pubspec.yaml`.

Main features:
- **Study sets:** make sets of flashcards (pictures on cards with Plus), share them, save other people's sets.
- **Study modes and games:** Flashcards, Test, True/False, Match, Speed Round, Memory.
- **Leaderboards** for Match and Speed Round. Scores are checked by the server (see [decisions](decisions.md)).
- **Progress:** learning/mastered per card, study streak (days in a row), achievements.
- **Smart review:** cards from all your sets come back right before you'd forget them ("Review" on home).
- **Offline study:** results studied without internet stay on the phone and are saved later.
- **Daily goal and streak freeze:** pick 10, 20, 30 or 50 cards a day; one missed day a week doesn't end the streak (two with Plus).
- **Cards from a photo or PDF:** AI suggests cards, you check them, then save them as a normal set.
- **Classes:** a teacher makes a class, shares a code, adds sets and sees who studied what (Profile → Classes).
- **Social:** posts, likes, profiles, reports, blocking people.
- **Plus:** paid plan through Waafi. History and receipts are in the app.
- **Languages:** English and Somali.

Important code:
- `lib/services/api_service.dart`: every call to the backend, caching, forced update and maintenance handling.
- `lib/providers/user_provider.dart`: the signed-in user, Plus status, logout.
- `lib/services/offline_queue.dart`: study results waiting to be sent.
- `lib/services/push_service.dart` and `deep_link_service.dart`: notifications and shared links.
- `lib/screens/`: all screens. `lib/Utils/`: helpers, routes, translations.
- `.env` (shipped inside the app): API address, public keys. Nothing secret can live there.

## The backend (`backend/`)

Laravel 12, PHP 8.4, MySQL 8. Nova 5 is the admin panel.

- `routes/api.php`: the app's API, all under `/api/v1`. Every request needs the API key header. Most need a login token (Sanctum, expires after 90 days).
- `routes/web.php`: public pages (`/terms`, `/privacy`, ...), share pages (`/s/{code}` sets, `/p/{code}` posts, `/u/{id}` profiles, `/c/{code}` class invitations), email unsubscribe.
- `routes/console.php`: scheduled jobs (below).
- `app/Http/Controllers/Api/`: one controller per area (study sets, feed, posts, subscription, ...).
- `app/Services/`: payments, subscriptions, achievements, leaderboard pushes.
- `app/Nova/`: admin screens (users, sets, posts, payments, plans, reports, ads, settings).
- `app/Models/Config.php`: settings you change in Nova (app name, reminder time, forced update, maintenance).

### Study features (Dec 2026)

Everything here is new. Nothing old was renamed or removed, so old app versions keep working.

| Feature | API | Code |
|---|---|---|
| Smart review | `GET /review?limit=`; `home` also sends `review.due` | `ReviewScheduler` |
| Offline study | `POST /study-sessions` takes `client_id` and `studied_at`; `POST /flashcards/progress` takes `answered_at` (all optional) | `StudySessionController`, `FlashcardProgressController` |
| Daily goal, streak freeze | `POST /user/daily-goal {cards}`; `me` sends `daily_goal`; `home?today=YYYY-MM-DD` sends `today` | `StreakService` |
| Cards from a photo or PDF | `GET /ai/cards` (how many are left), `POST /ai/cards` (file) | `AiCardController`, `AiCardMaker` |
| Classes | see below | `StudyClassController`, `StudyClass` |
| Block user | `GET /blocks`, `POST` / `DELETE /users/{id}/block` | `BlockController`, `UserBlock`; app: `BlockService` |

Classes (all need login):

| Endpoint | Who | What |
|---|---|---|
| `GET /classes` | everyone | my classes, owned and joined |
| `POST /classes {name}` | everyone | new class (max 10) |
| `POST /classes/join {code}` | everyone | join (max 200 students, 10 tries a minute) |
| `GET /classes/{id}` | teacher, students | the class and its sets (code only for the teacher) |
| `POST /classes/{id}/leave` | student | leave |
| `PUT` / `DELETE /classes/{id}` | teacher | rename / delete |
| `POST /classes/{id}/code/reset` | teacher | new code, the old one stops working |
| `POST /classes/{id}/sets {study_set_id}`, `DELETE /classes/{id}/sets/{setId}` | teacher | add (max 100) / take out a set |
| `DELETE /classes/{id}/members/{userId}` | teacher | remove a student |
| `GET /classes/{id}/progress` | teacher | who studied what |

### Scheduled jobs

The server must run `php artisan schedule:run` every minute (cron).

| Job | When |
|---|---|
| Expire unpaid payments | every 5 minutes |
| Daily study reminder push | the time set in Nova (`daily_reminder_time`, default 19:00) |
| "We miss you" emails | daily |
| Remove unused card pictures | 03:00 |
| Remove expired login tokens | 03:30 |
| Remove old game runs | daily |

### Payments (Plus)

1. The app calls `POST /subscription/subscribe` with a plan and phone number.
2. The backend asks Waafi to charge. The user confirms on their phone.
3. Waafi answers, or later calls `POST /waafi/webhook`. The payment becomes paid, and Plus is turned on (`SubscriptionService`).
4. The app polls `GET /subscription/payments/{reference}`. A "Plus is on" push is also sent.

## Tests

| Part | Command | Where it runs |
|---|---|---|
| Backend | `cd backend && php artisan test` | GitHub Actions, on SQLite and MySQL 8.4, plus `composer audit` |
| App | `cd app && flutter analyze && flutter test` | GitHub Actions |
