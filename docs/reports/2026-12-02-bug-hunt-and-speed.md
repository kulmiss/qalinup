# Bug hunt + speed boost: Ilays / QalinUp (2 Dec 2026)

Done on the old repos (`kulmiss/ilays` branch `claude/bug-hunt-2026-12`, `kulmiss/ilays_flutter` branch `claude/app-bug-hunt-2026-12`). Both are included in this repo. Commit hashes below are from the old repos and are kept in this repo's history.

## 1. Bugs

| # | Where | What | How bad | Test that proves it | Fixed? |
|---|---|---|---|---|---|
| 1 | tests | The test suite crashed before running any test (helper named `run()`) | High | whole suite (41 → runs) | yes, 2402842 |
| 2 | migrations | `migrate:rollback` failed on MySQL (index needed by a foreign key), so a bad deploy couldn't be undone | High | MigrationsTest (failed on MySQL) | yes, df80c44 |
| 3 | migrations | Rollback failed on SQLite (`uid` column) | Medium | MigrationsTest (failed on SQLite) | yes, df80c44 |
| 4 | composer | 27 known security advisories (Laravel, Symfony, webauthn, grpc) | High | `composer audit` 27 → 0 | yes, 63a0123 |
| 5 | every GET route | `?lang[]=x` crashed the language middleware (500) | High | ApiFuzzTest (27 routes crashed before) | yes, 09547d9 |
| 6 | payments | `platform`/`app_version` as a list crashed the payment note *after* the answer was sent; a declined payment could stay "pending" | Medium | ApiFuzzTest | yes, 09547d9 |
| 7 | subscribe, onboarding | Lists reached the database check before the type check (500 on MySQL) | Medium | ApiFuzzTest (MySQL) | yes, 09547d9 |
| 8 | support report | `report.logs` as a list, or device fields longer than their columns (500) | Medium | ApiFuzzTest | yes, 09547d9 |
| 9 | name, push token, reset progress, search, topics, home, Waafi webhook | Wrong input types / huge text / missing set gave 500 | Low–Medium | ApiFuzzTest | yes, 09547d9 |
| 10 | live site | No security headers; `X-Powered-By: PHP/8.4.28` | Medium | SecurityHeadersTest (failed before) | yes, f585989 |
| 11 | repo | `database/ilays.sql`: a full DB dump with 33 users, password hashes, 10 phone numbers, tokens | High | gitleaks | removed, 11481e5 (**still in git history**) |
| 12 | achievements | 255 DB queries per page (202 cache lookups for the app name) | Medium | QueryCountTest (failed: 254) | yes, d68e62f |
| 13 | public pages | No `<main>`, no top heading, skipped heading levels (screen readers) | Low | PageStructureTest + axe | yes, 49b87c2 |
| 14 | info pages | No meta description (Lighthouse SEO 91) | Low | Lighthouse | yes, 4c779af |
| 15 | app: links | After logout, a shared link opened on top of the Login screen (needs a signed-in user) | Medium | deep_link_test (failed before) | yes, d5655aa + 2394985 |
| 16 | app: logout | A second account on the same app run never sent its device info (`reset()` was never called) | Low | logout_test (failed before) | yes, d5655aa |
| 17 | app: build | `flutter build apk --release` stopped with "key.properties is missing" (the Play-bundle guard matched APK tasks too) | Low (dev only) | build apk vs build appbundle | yes, 5b007f3 |

**Checked and fine:**
- No user can read or change another user's data (AuthorizationTest, 7 tests).
- Nova locks after 5 wrong passwords and is closed to app users and app tokens.
- All 6 scheduled jobs run without errors and never send twice (SchedulerTest).
- No unescaped HTML, no mass assignment, and avatar downloads can't be pointed at internal addresses (no SSRF).
- Cookies are secure, httponly and samesite.
- App: HTTPS only (no cleartext), app links verified (`assetlinks.json` OK), all icon buttons have labels for screen readers, every timer is cancelled on close, logout clears the token and the cached API data.
- App secrets scan (gitleaks, full history): only Firebase/Google API keys and the API key in `.env`. These are inside every APK anyway. No keystore or `key.properties` in git.

## 2. Speed (MySQL 8, realistic data: 5k users, 15k sets, 180k cards, 60k sessions, 200k progress rows; medians of 3 rounds × 5 runs)

| What | Before | After |
|---|---|---|
| Home screen | 638 ms | **~300 ms (−51%)** |
| Achievements | 131 ms, 255 queries | **~54 ms, 53 queries (−58%)** |
| "Recent learners" query (table grows daily) | 41 ms | 24 ms now; 4 ms as data ages (new index) |
| Other 17 API endpoints | 3–110 ms | unchanged (checked old vs new, alternating) |
| Live landing page (Lighthouse mobile) | Perf 100 · A11y 98 · BP 100 · SEO 100 · LCP 1.1 s · CLS 0 · 11 KB | A11y/SEO now 100 locally |
| Live /terms | A11y 96 · SEO 91 | 100 / 100 locally |
| Public pages (axe, 12 pages × phone/desktop) | 1–3 issues per page | **0** |

- **Same answers:** the home screen was compared for 300 users, old code against new code on the same data. 0 differences.
- **Same look:** screenshots of 22 page/size pairs were compared before and after. Pixel-identical.

**Live server (read-only):** simple PHP pages spend ~0.4 s in PHP. Locally the same page takes 23 ms with OPcache and **134 ms without**. Most likely OPcache is off on the host, and the deploy cleared Laravel's caches (`optimize:clear`) without rebuilding them.

## 3. Security: things the owner must do

1. **The database dump is in the git history** (commits Oct 7–10). Options: (a) rewrite the history (needs everyone to re-clone), (b) accept the risk. **Either way:** change the Nova admin password if it's the same as on Oct 10.
2. **App:** `.env` and `google-services.json` are tracked in git. They are public in the APK anyway, so there's nothing to rotate.
3. **FTP password** that was in `.vscode/sftp.json` (local only): delete that FTP account in cPanel or change its password.
4. **Logs keep IP addresses.** Use `LOG_STACK=daily` and `LOG_DAILY_DAYS=14` on the server.
5. **cPanel:** turn on **OPcache**.

## 4. Tests

| | Before | After |
|---|---|---|
| Laravel tests | 41 written, **0 could run** (fatal error) | **61 passing** (404 checks) on SQLite **and** MySQL |
| Fuzz | none | ~4,000 broken requests to all 60 API routes per run |
| CI | none | GitHub Actions: tests on SQLite + MySQL 8.4, composer audit |
| Flutter tests | 10 passing | **13 passing**; `flutter analyze`: 0 errors, 0 warnings |
| App CI | none | GitHub Actions: analyze + test |

## 5. Not tested, and why

- App release build, APK size, start time: the build here was blocked by Maven Central (HTTP 429).
- App screens by hand (offline, rotation, big text) and a real device: not available.
- The live database and live server settings: read-only rule.
- Nova pages in a browser: needs an admin login. Covered by access tests only.
- Backups and a restore test on the server: no server access.

## 6. Honest scores (out of 10)

| Area | Score | Why |
|---|---|---|
| Features | 8 | Rich and working; trial removed on purpose |
| Reliability | 8 | Crashes fixed, rollbacks work, jobs safe |
| Security | 7 | Strong auth and permissions; old DB dump in history, OPcache/logs on the server |
| Speed | 7 | API fast after fixes; live PHP boot slow (server setting) |
| Design / accessibility | 9 | Clean, 0 axe issues, Lighthouse 100s |
| Tests | 8 | 61 tests on 2 databases, fuzz, CI; app tests thin |
| **Overall** | **8** | |

## 7. Deploy notes

The deploy and rollback steps now live in [docs/deploy.md](../deploy.md). This deploy added one migration (an index on `study_sessions`), and no API field was renamed or removed.
