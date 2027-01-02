# Run it on your PC

## 1. Get the code

```
git clone https://github.com/kulmiss/qalinup
cd qalinup
```

## 2. Backend (`backend/`)

You need PHP 8.4, Composer and MySQL (Laragon has all three).

```
cd backend
composer install
copy .env.example .env          # Windows (cp on Mac/Linux)
php artisan key:generate
```

In `.env`, set at least:
- `DB_CONNECTION=mysql`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`
- `APP_API_KEY`: must match `APP_SECRET_KEY` in `app/.env`
- `FIREBASE_CREDENTIALS`: path to the Firebase service-account JSON (needed for sign-in and push)
- `WAAFI_*`: payment keys. Locally, `WAAFI_FAKE=true` approves every payment without real money.
- `ADMIN_EMAIL`, `ADMIN_PASSWORD`: the first Nova admin. Without them, the seeder uses `admin@admin.com` with the password `admin` on your PC, and a random password (shown once) on a server.

Then:

```
php artisan migrate
php artisan db:seed          # admin login, settings, Plus plans, badges, official content
php artisan serve            # http://127.0.0.1:8000
```

Admin panel: `http://127.0.0.1:8000/admin`. Sign in with the `ADMIN_EMAIL` / `ADMIN_PASSWORD` admin. `php artisan nova:user` makes more admins.

**Laragon tip:** point the Laragon site at `qalinup\backend\public`.

### Backend tests

```
php artisan test
```

The tests use an in-memory SQLite database, so they never touch your real data. To test on MySQL like the live server, create an empty database whose name ends in `_test`, then run:

```
set DB_CONNECTION=mysql& set DB_DATABASE=ilays_test& php artisan test
```

## 3. App (`app/`)

You need Flutter (stable channel) and Android Studio.

```
cd app
flutter pub get
flutter run
```

`app/.env` sets the API address (`BASE_URL`, the live server by default). The app only allows HTTPS, so a local `http://` backend won't work from the phone. Use the live API, or an HTTPS tunnel to your PC.

### App tests

```
flutter analyze
flutter test
```

### Release build

See [deploy.md](deploy.md#app-release).

## 4. Landing page pictures

The website's front page (`backend/resources/views/landing.blade.php`) shows real app screens with made-up demo data. When the app's look changes, take them again:

```
cd app
flutter test tool/landing_screenshots_test.dart
```

The PNG files land in `app/build/landing/`. Save each one as WebP in `backend/public/landing/`, two times: 640 pixels wide under the same name (`home-light.webp`), and 400 pixels wide with `-400` (`home-light-400.webp`). Phones get the small one. For emoji in the pictures, run it on Linux with the Noto Color Emoji font.

To look at 37 app screens at once (light, dark, small phone, big Somali text, empty account), all with demo data:

```bash
flutter test tool/ui_screens_test.dart
```

The pictures land in `app/build/ui/`.
