# Deep bug hunt: Ilays / QalinUp (22 Dec 2026)

Follows the [2 Dec report](2026-12-02-bug-hunt-and-speed.md). Done on the same two branches of the old repos, both included in this repo. Commit hashes below are from the old repos and are kept in this repo's history.

## Bugs fixed

Each one has a test that failed before the fix and passes after.

| # | Where | Bug | Cause | Fix | Test | Commit |
|---|---|---|---|---|---|---|
| 18 | Backend, scheduler | A reminder time typed wrong in Nova (`25:00`, `18:60`) stopped **every** scheduled job: payment expiry, token pruning, emails. `7pm` silently became 07:00. | The Nova text went straight into `dailyAt()`; a bad cron time makes `schedule:run` crash before anything runs. | Anything that isn't `HH:MM` falls back to 19:00. | ScheduleConfigTest (3 of 7 failed); also ran `schedule:run` before/after | 0035c40 |
| 19 | Backend, Match + Speed Round | A score re-sent while the first was still saving counted twice: 2 plays, 2 "you were passed" pushes, or a 500 error. | Check `used_at`, save, then set `used_at`: two requests could both pass the check. | The run is claimed with one atomic update; only the first request saves. | GameRunRaceTest (2 failed) | 96664f8 |
| 20 | Backend, 6 lists | My sets, recent, saved, my posts, a user's sets/posts skipped or repeated items made in the same second (2 of 45 missing in the test). | Ordered only by a timestamp; MySQL can order equal rows differently on each page. | Also order by id. | ListPagingTest on MySQL | 44255f7 |
| 21 | Backend, packages | 40+ new security advisories since Dec 2 (Laravel, Fortify login throttle/timing, Symfony, Guzzle, Carbon...). | New advisories published. | Updated within the current version limits (no major upgrades). | `composer audit`: 0; 76 tests on SQLite + MySQL; Nova login page loads | 02ea761 |
| 22 | App, create/edit set | A title or card of only spaces passed the form; the server then refused it with a technical message. | The form checked `isEmpty`, but saved the trimmed text. | The checks trim too ("Please enter a title" / "Required"). | create_set_validation_test | b93dc2f |
| 23 | App, Plus | Plus confirmed later by the payment webhook stayed locked in the open app until a restart. | The app ignored the "Plus is on" push. | That push (shown or tapped) now switches the app to Plus. | push_premium_test | 503f06c |
| 24 | App, in-app pages | The email links in Terms/Privacy/Delete account (9 links) showed an error page. | The WebView tried to open `mailto:` itself. | Non-web links open their app (email, phone, WhatsApp). | html_viewer_links_test | d769ece |

Each time, I also searched for the same kind of bug elsewhere: other Nova values, other "check then save" code, every paged list, every form check, and every WebView.

## Tests now

| | Dec 2 | Dec 22 |
|---|---|---|
| Laravel | 61 | **76 passing** (498 checks), on SQLite **and** MySQL 8 |
| Flutter | 13 | **16 passing**; `flutter analyze`: 0 errors, 0 warnings |
| composer audit | 0 | 40+ new, now **0** again |

## Not fixed

These need a decision or are very rare. They are tracked in [known-issues.md](../known-issues.md).

## Not tested, and why

- Real phone / emulator (screens, offline, rotation): not available.
- Release APK build and size: Maven Central blocked the workspace.
- PHP static analysis (PHPStan): couldn't be installed.
- Live site, live database, Nova logged in: read-only rule, no admin login.
