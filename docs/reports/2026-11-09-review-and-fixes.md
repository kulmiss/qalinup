# Ilays / QalinUp: review and fixes (9 Nov 2026)

Projects: Flutter app `ilays_flutter`, Laravel backend `C:\laragon\www\ilays` (Nova 5.7.6, Laravel 12). They're now `app/` and `backend/` in this repo.

## Decisions
- **No free trial.** The server always sends `trial_available: false`; the trial endpoint, `canUseTrial` and Nova "Trial days" field are removed. The app button says "Upgrade to Plus".
- **The phone number is locked only after a successful payment.** Typing a number (at checkout or the old Settings sheet) no longer links it. `PaymentService::markPaid` links it unless another account owns it. The `/user/phone` endpoint now refuses.
- **Share links use random codes.** `/s/{code}` and `/p/{code}`; old numeric links open public items only. "Anyone with the link" items open for the owner, or for people who opened them with the code (`link_accesses` table, backfilled from bookmarks, sessions, scores, progress and likes).
- **Forced update.** Nova `app_update.minimum_version` may be a build number (`366`, recommended, works for every app version) or a version (`3.67.0`, compared with the new `X-App-Version-Name` header; apps too old to send it are treated as outdated).
- **Login tokens expire after 90 days** (`SANCTUM_EXPIRATION_MINUTES`). They're pruned daily.
- **Nova two-factor login is enabled.** Each admin turns it on under User Security.
- **The old login without an ID token is removed.**
- **Leaderboards are checked against the server's clock.** The app calls `POST study-sets/{id}/game-runs` when the clock starts and sends `run` with the score. Match times must match real elapsed time. Speed Round points must be possible for the correct/wrong answers and best streak. Scores without a run are refused (old app versions).

## Known limits
- A score that couldn't be sent right at the end of a game (no internet) can't be saved later.
- Client-side games can never be made 100% cheat-proof; the server checks just make faked numbers fail.
- Old app versions share numeric links, which no longer open "anyone with the link" items for other people.

## Other findings still open (from the review)
No real tests in either project (the Flutter test is the default counter test). A release build falls back to debug signing. The feed can skip items created in the same second. Unused env keys and template leftovers remain. Leftover files: `fake_like.php`. Code shrinking is off.

(Later: tests, release signing and the feed paging were fixed in Dec 2026. See the next reports.)
