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
