# Deploy the backend, release the app

## Backend

Live today: cPanel hosting (`tonic.hostns.io`, LiteSpeed), site **ilays.kulmiss.com**, MySQL on the same account.

The server runs a clone of this repo in `~/qalinup` since 27 Dec 2026 (before that: the old `kulmiss/ilays` clone).

| What | Value |
|---|---|
| Document root (cPanel → Domains) | `qalinup/backend/public` |
| PHP | 8.4, `/opt/alt/php84/usr/bin/php` |
| Cron, every minute | `/opt/alt/php84/usr/bin/php ~/qalinup/backend/artisan schedule:run` |
| Not in git, only on the server | `backend/.env`, `backend/storage/app` (pictures, Firebase key) |
| Old folder | `~/ilays.kulmiss.com`: kept as a fallback, delete it after a week or more |

**Go back to the old folder** (while it still exists): set the document root back to `ilays.kulmiss.com`, point the cron job at `~/ilays.kulmiss.com/artisan`, and run `php artisan cache:clear` there. Don't undo the database changes: the old code works with them.

cPanel can show "500 Request Timeout" when you save a document root, although the change was saved. Check it with `uapi DomainInfo single_domain_data domain=ilays.kulmiss.com | grep documentroot` before you try again.

**When this repo becomes private,** `git pull` on the server needs a read-only deploy key (GitHub → Settings → Deploy keys, without write access). The live site itself keeps working.

### Every deploy

```
# 1. back up the database first
cd ~/qalinup && git pull
cd backend
composer install --no-dev --optimize-autoloader
php artisan migrate --force
php artisan optimize:clear && php artisan optimize
```

### Study features (Dec 2026): extra steps, once

1. **Before `php artisan optimize`,** add to `backend/.env`:
   ```
   ANTHROPIC_API_KEY=...            # from console.anthropic.com; empty = the feature stays off
   ANTHROPIC_MODEL=claude-haiku-5-5 # must be a model that allows forced tool use (Haiku)
   ```
   Set a monthly spending limit in the Anthropic console too.
2. **PHP** (cPanel → Select PHP Version → Options): `upload_max_filesize` at least `10M`, `post_max_size` at least `12M`. Extensions `gd` and `exif` on. The web server must allow a request of 60 seconds or a little more.
3. **The database changes are done** (27 Dec 2026): 6 migrations, `2026_12_02_100000` to `2026_12_27_140000`. They only added an index, columns and tables.
4. **Nova → Settings** has 3 new values, already filled in: `ai_cards_enabled` (1), `ai_cards_free_per_month` (3), `ai_cards_plus_per_month` (50).
5. **Release the app after the backend.** The old app works fine with the new backend.

To remove these features from the database: `php artisan migrate:rollback --step=6`. This deletes review dates, daily goals and classes. Never run it while the new code is live, because that code needs these tables. The old code works with or without them.

### Block user (Dec 2026): once

`php artisan migrate --force` adds the table `user_blocks`. Run it right after `git pull`: until then the feed, profiles and search give errors. The old app works fine with the new backend; release the new app after it.

### Photo clean-up: once

After the deploy that adds it, clean the photos that are already on the server (new ones are cleaned on upload). Back up `storage/app/public` first.

```
php artisan photos:clean --dry-run    # only counts
php artisan photos:clean
```

### Website pages (ready-made files)

- The first visitor makes a page, and it's saved in `backend/public/ready/`. After that the web server sends the file itself, without PHP. That's why the pages open fast.
- `php artisan optimize:clear` (in every deploy) deletes the files, so the new version shows. Saving a setting in Nova does it too, and so does the cron job, once an hour. By hand: `php artisan pages:clear`.
- The folder `backend/public/ready` must be writable. If it isn't, everything still works, only slower.
- It's on when `APP_ENV=production` and only for the address in `APP_URL`. To switch it off: `READY_PAGES=false` in `.env`, then `php artisan optimize:clear && php artisan optimize`.
- On Nginx the rules in `.htaccess` don't work: the pages then come from PHP, as before.
- **Deploy this website only when the app is on Google Play:** its buttons open the store page.
- **WhatsApp button for Plus:** shown when Nova → Settings → `support` has a `whatsapp` number, for example `{"whatsapp": "+252 61 1234567"}`. The app uses the same number.

### http goes to https

- `backend/public/.htaccess` sends website visitors from `http://` to `https://`. cPanel's "Force HTTPS Redirect" switch is locked on this server, and isn't needed.
- Not sent on: the API, sent forms and `/.well-known/` (SSL renewal needs it). Other addresses (localhost, a test site) stay on http too.
- **The SSL certificate must always be valid.** Check: `https://ilays.kulmiss.com` opens without a warning.
- If the domain changes, change it in that file too. On Nginx, make the same rule in the site's config.
- Check after a deploy: `curl -I http://ilays.kulmiss.com/faq` shows `301` and `https://ilays.kulmiss.com/faq`. `curl -I https://ilays.kulmiss.com/faq` shows `200`.

### Rollback

```
cd ~/qalinup && git log --oneline -5      # find the last good commit
git checkout <good-commit>
cd backend
composer install --no-dev --optimize-autoloader
php artisan migrate:rollback --step=1     # only if that deploy added a migration
php artisan optimize:clear && php artisan optimize
```

Afterwards, go back to `main` with `git checkout main`.

### Server settings to keep on

- **OPcache on** (cPanel → Select PHP Version → Extensions). Pages are about 5× faster with it.
- `APP_ENV=production`, `APP_DEBUG=false`.
- Logs: `LOG_STACK=daily`, `LOG_DAILY_DAYS=14`.
- **Daily database backups, stored off the server.**

### Moving to the VPS later

Clone this repo, copy `backend/.env` and `backend/storage/app` from the old server, then run the "Every deploy" steps. You'll also need: PHP 8.4 with OPcache, MySQL 8, Nginx (or Apache) with the site root at `backend/public`, HTTPS (Let's Encrypt), the cron line, and the database imported from a backup. Then switch the domain's DNS to the VPS.

## App release

Signing needs `app/android/key.properties` and the upload keystore. They are on your PC only, never in git. Keep a safe copy: if the upload key is lost, you have to ask Google to reset it.

1. Raise the version in `app/pubspec.yaml`, e.g. `version: 3.68.0+368` (the number after `+` must always go up).
2. Make sure the backend changes the app needs are **deployed first**.
3. Build:
   ```
   cd app
   flutter build appbundle --target-platform android-arm64,android-x64
   ```
   (or `.\build.ps1`). Output: `app/build/app/outputs/bundle/release/app-release.aab`.
4. Test the release on a real phone (internal testing track).
5. Upload to Google Play Console → Production.
6. Optional: force old versions to update with Nova → Settings → `app_update.minimum_version` = the new build number (e.g. `368`).
