# Deploy the backend, release the app

## Backend

Live today: cPanel hosting (`tonic.hostns.io`, LiteSpeed), site **ilays.kulmiss.com**, MySQL on the same account.

### One-time: switch the server to this repo

The server today runs a clone of the old `kulmiss/ilays` repo. The code is the same; only the folder changes: the Laravel project is now in `backend/`. Do this once, when the site is quiet:

1. **Back up the database:** cPanel → phpMyAdmin → Export (or `mysqldump`). Also download the old folder's `.env` and `storage/app` (uploaded card and post pictures).
2. **Clone this repo next to the old one** (in cPanel Terminal or SSH):
   ```
   cd ~
   git clone https://github.com/kulmiss/qalinup.git
   cd qalinup/backend
   composer install --no-dev --optimize-autoloader
   ```
3. **Bring over what isn't in git:**
   ```
   cp ~/OLD_FOLDER/.env ~/qalinup/backend/.env
   cp -a ~/OLD_FOLDER/storage/app/. ~/qalinup/backend/storage/app/
   cd ~/qalinup/backend && php artisan storage:link
   ```
   `OLD_FOLDER` is where the old clone lives.
4. **Point the website at the new folder:** cPanel → Domains → ilays.kulmiss.com → Document Root = `qalinup/backend/public`.
5. **Update the cron job** (cPanel → Cron Jobs), every minute:
   ```
   cd ~/qalinup/backend && php artisan schedule:run >> /dev/null 2>&1
   ```
6. **Finish:**
   ```
   php artisan migrate --force
   php artisan optimize:clear && php artisan optimize
   ```
7. **Check:** the website, `/admin` login, and the app (sign in, open a set). Keep the old folder for a week as a fallback, then delete it.

Nothing changes for users: same domain, same API addresses, same database. The Waafi webhook address stays the same.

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
3. **`php artisan migrate --force`** runs 5 new migrations (`2026_12_27_100000` to `2026_12_27_140000`). They only add columns and tables.
4. **Nova → Settings** has 3 new values, already filled in: `ai_cards_enabled` (1), `ai_cards_free_per_month` (3), `ai_cards_plus_per_month` (50).
5. **Release the app after the backend.** The old app works fine with the new backend.

To go back: `php artisan migrate:rollback --step=5` (this deletes review dates, daily goals and classes).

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

Same steps as the one-time switch above, on the VPS. You'll also need: PHP 8.4 with OPcache, MySQL 8, Nginx (or Apache) with the site root at `backend/public`, HTTPS (Let's Encrypt), the cron line, and the database imported from a backup. Then switch the domain's DNS to the VPS.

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
