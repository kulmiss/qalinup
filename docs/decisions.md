# Decisions

Why things work the way they do. Add a line (with the date) when you decide something new.

## Payments and Plus (Nov 2026)

- **No free trial.** The server always sends `trial_available: false`. The app button says "Upgrade to Plus".
- **The phone number is locked only after a successful payment.** Typing a number doesn't link it. `PaymentService::markPaid` links it, unless another account owns it. `POST /user/phone` refuses (old apps only).
- **Plus confirmed later is still delivered.** If the app stops waiting, the Waafi webhook can still turn Plus on, and the app switches to Plus when the "Plus is on" push arrives (Dec 2026).

## Accounts and security (Nov 2026)

- **Login tokens expire after 90 days** (`SANCTUM_EXPIRATION_MINUTES`). Expired ones are removed daily.
- **Nova two-factor login is enabled.** Each admin turns it on under User Security.
- **The old login without a Firebase ID token is removed.**
- **Security headers** on every response (nosniff, frame options, referrer policy, HSTS on HTTPS). `X-Powered-By` is hidden (Dec 2026).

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

## API compatibility (always)

- Old app versions stay on people's phones. API fields and URLs may be **added**, never renamed or removed without a plan.
- Wrong input gets a 4xx answer with a message, never a 500.

## Repo (Dec 2026)

- **One repo (`kulmiss/qalinup`)** for the app, the backend and the docs, with the full history of both old repos.
- The old repos `kulmiss/ilays` and `kulmiss/ilays_flutter` will be archived (read-only) once this one is in use.
