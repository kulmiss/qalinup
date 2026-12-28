# Known issues and open questions

Last updated 27 Dec 2026. Remove a line when it's done.

## Needs a decision

- **The old database dump is still in the git history.** `backend/database/ilays.sql` (33 users, password hashes, 10 phone numbers) was deleted in Dec 2026, but old commits still contain it, in this repo too. Options: rewrite the history (everyone re-clones), or accept the risk. Either way, change the Nova admin password if it's the same as in Oct 2026.
- **Payment "check again" can show the previous attempt's result.** If the Pay request is lost (no internet) within 5 minutes of a failed attempt, the app shows that older failure. No money is involved. A clean fix needs a small new API option.
- **Topic counts cache:** caching them for 10 minutes would make topics about 50× faster, but counts would lag up to 10 minutes.
- **Major upgrades** (Laravel 13, PHPUnit 13): not needed yet.

## Known limits

- A game score that couldn't be sent at the end of a game (no internet) can't be saved later.
- Client-side games can never be 100% cheat-proof. The server checks only make faked numbers fail.
- Old app versions share numeric links, which no longer open "anyone with the link" items for other people.
- Very old apps (without `async` payments): a double tap on Pay can show "Confirm on your phone" as success.
- Account deletion removes the user's card pictures without checking whether the same picture file is also used in someone else's set. That needs the same file reused by hand, so it's very unlikely.
- Names with combining accent marks (e.g. Arabic with tashkeel) are refused as "Use letters only".

- **AI cards were only tested with fake answers.** The real AI has never been called, so try a few real photos and PDFs after adding the key.
- A student who was removed from a class can join again with the code. Make a new code to stop that.
- Class progress shows everything a student did in a set, also from before they joined the class.
- Page counting for unusual PDFs is our own code. A PDF it can't count is refused.
- Offline results wait on one phone. Logging out deletes the ones that weren't sent.
- The new Somali texts were not checked by a native speaker.
- The public share pages (`/p`, `/s`, `/u`) need no login, so a blocked person can still open those links in a browser.

## Server to-do

- Add `ANTHROPIC_API_KEY` for AI cards (see [deploy](deploy.md)). Until then the button is hidden.

- Turn on **OPcache** on the host.
- Set `LOG_STACK=daily`, `LOG_DAILY_DAYS=14`.
- Set up **daily database backups** stored off the server.
- Remove the old FTP account whose password was once in `.vscode/sftp.json`.

## App to-do

- Try on a real phone: taking a photo and picking a PDF, studying in airplane mode, and opening a class link.

- `app/.env` and `app/android/app/google-services.json` are tracked in git. They only hold public values (they ship inside the app), so nothing needs changing, but keep real secrets out of them.
- Release build size and start time haven't been measured.
