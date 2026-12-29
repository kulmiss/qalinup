# Decisions

Why things work the way they do. Add a line (with the date) when you decide something new.

## Payments and Plus (Nov 2026)

- **No free trial.** The server always sends `trial_available: false`. The app button says "Upgrade to Plus".
- **The phone number is locked only after a successful payment.** Typing a number doesn't link it. `PaymentService::markPaid` links it, unless another account owns it. `POST /user/phone` refuses (old apps only).
- **Plus confirmed later is still delivered.** If the app stops waiting, the Waafi webhook can still turn Plus on, and the app switches to Plus when the "Plus is on" push arrives (Dec 2026).
- **One phone number gets at most 10 payment requests an hour,** whichever account sends them (Dec 2026).

## Accounts and security (Nov 2026)

- **Login tokens expire after 90 days** (`SANCTUM_EXPIRATION_MINUTES`). Expired ones are removed daily.
- **Nova two-factor login is enabled.** Each admin turns it on under User Security.
- **The old login without a Firebase ID token is removed.**
- **Security headers** on every response (nosniff, frame options, referrer policy, HSTS on HTTPS). `X-Powered-By` is hidden (Dec 2026).

- **Admin panel (Dec 2026):** a new password signs the admin out on every other browser. Password reset emails only go to admins.
- **Uploaded photos** are saved without their hidden notes (place, phone model). The picture itself doesn't change (Dec 2026).
- **Every rate limit in `routes/api.php` has its own name.** Without a name, all limits share one counter (Dec 2026).
- **Website visitors on http go to https,** by a rule in `backend/public/.htaccess`. The API is left out, so an old app or a payment callback never breaks on it (Dec 2026).

## Sharing (Nov 2026)

- **Share links use random codes:** `/s/{code}` for sets, `/p/{code}` for posts. Old numeric links open public items only.
- "Anyone with the link" items open for the owner, or for people who opened them with the code (`link_accesses` table).

## App updates (Nov 2026)

- **Forced update:** Nova `app_update.minimum_version` may be a build number (`366`, recommended, works for every app version) or a version (`3.67.0`, compared with the `X-App-Version-Name` header; apps too old to send it are treated as outdated).

## Leaderboards (Nov 2026)

- **Scores are checked against the server's clock.** The app calls `POST study-sets/{id}/game-runs` when the game clock starts, and sends `run` with the score.
- Match times must match real elapsed time. Speed Round points must be possible for the answers given.
- Scores without a run are refused (old app versions).
- Each run counts once, even if the app sends the score twice (Dec 2026).

## Settings typed in Nova (Dec 2026)

- `daily_reminder_time` must be `HH:MM`. Anything else falls back to 19:00, so one typo can't stop the other scheduled jobs.

## Study features (Dec 2026)

- **When a card comes back (smart review):** known → 1 day, then 3 days, then the last wait × "ease" (starts at 2.5), at most 365 days. Missed → due right away, starts over, and ease goes down. Answering a card early doesn't change its date.
- **Cards studied before this feature:** "learning" cards are due at once, "mastered" cards one day after their last answer.
- **Offline results count for the real day,** at most 7 days late, never in the future. Each result is saved once, even if it's sent twice. For a card, the newest answer wins.
- **Streak freeze:** every week (Monday to Sunday) has 1 freeze, 2 with Plus. It's used by itself for one missed day. That day doesn't add to the streak number. Two missed days in a row always end the streak. Unused freezes don't carry over. It counts for old weeks too, so some people's streak goes up after the update.
- **AI cards:** 3 a month free, 50 with Plus (Nova settings). Only a try that gives cards counts. At most 100 tries a day per person, because failed tries cost money too. The photo or PDF is never kept.
- **AI model:** Claude Haiku, the cheapest. `ANTHROPIC_MODEL` must be a model that allows forced tool use; the newest Sonnet and Opus models refuse it.
- **Who can open a set in a class:** the teacher and the students, also when it's one of the teacher's private sets. It stops when the set is taken out, the student leaves or is removed, or the class is deleted.
- **Someone else's set in a class** closes for everybody when its owner makes it private. A teacher can only open up their own private sets.
- **Students never edit through a class,** and private class sets don't show up in search or on share pages.
- **Joining tells the student** that the teacher will see their name and what they study in the class. A class link (`/c/{code}`) fills in the code, but the person still has to say yes.

## Blocking people (Dec 2026)

- **A block works both ways:** neither sees the other's profile, posts, sets, likes in notifications or search results. Links opened in the app don't work either. The blocked person is never told.
- **Nothing is deleted.** After an unblock everything is back, saved sets too.
- **Leaderboards:** the two don't see each other, and the ranks close up without a gap. No "beat your score" pushes between them.
- **Classes you are both in keep working,** or a student couldn't do homework. New joins across a block are refused: the blocked person sees "No class has this code", the one who blocked is told to unblock first.
- **Admins can't be blocked.** They are hidden from everyone anyway.
- New lists of other people's things must use `notBlockedFor()` or `UserBlock::hide()`.

## Website (Dec 2026)

- **One design for every public page:** `resources/views/site/layout.blade.php`. The app opens Help, Terms, Privacy and About too: there the header, footer and buttons are hidden and the app's own colours are used.
- **The front page starts with 5 cards to try** (the owner picked this design). The first screen has no pictures, so it shows at once. The waiting days on the page (1, 3, 8, 20, 50) are counted by the app's own `ReviewScheduler`.
- **No sessions or cookies on the public pages** (`routes/site.php`), so they can be saved as files. See `docs/deploy.md`.
- **No Admin Login link** on the website. The address `/admin` still works.
- No made-up reviews, ratings or user numbers. Names in the pictures are examples, and the page says so.

## API compatibility (always)

- Old app versions stay on people's phones. API fields and URLs may be **added**, never renamed or removed without a plan.
- Wrong input gets a 4xx answer with a message, never a 500.

## Repo (Dec 2026)

- **One repo (`kulmiss/qalinup`)** for the app, the backend and the docs, with the full history of both old repos.
- The old repos `kulmiss/ilays` and `kulmiss/ilays_flutter` will be archived (read-only) once this one is in use.
