<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * The Nova admin account (log in at /admin).
 *
 * Set ADMIN_EMAIL, ADMIN_PASSWORD and ADMIN_NAME in .env. Without them:
 * admin@admin.com, with the password "admin" on your own PC and a random
 * one (shown once) on a server. Skips if an admin already exists.
 *
 *   php artisan db:seed --class=AdminSeeder --force
 */
class AdminSeeder extends Seeder
{
    public function run(): void
    {
        if (User::where('is_admin', true)->exists()) {
            $this->command?->info('Admin: already exists.');

            return;
        }

        $email    = strtolower(trim((string) (env('ADMIN_EMAIL') ?: 'admin@admin.com')));
        // The easy default is for your own PC only, never for a real server.
        $default  = app()->environment('local', 'testing') ? 'admin' : Str::password(20, symbols: false);
        $password = (string) (env('ADMIN_PASSWORD') ?: $default);
        $name     = (string) (env('ADMIN_NAME') ?: 'Admin');

        $user = User::firstOrNew(['email' => $email]);
        $user->forceFill([
            'name'     => $name,
            'password' => Hash::make($password),
            'uid'      => $user->uid ?? 'admin_' . Str::lower(Str::random(12)),
            'status'   => true,
            'is_admin' => true,
        ])->save();

        $this->command?->info("Admin: {$user->email} (id {$user->id}).");

        if (! env('ADMIN_PASSWORD') && $password !== 'admin') {
            $this->command?->warn("⚠️  Password (shown only once, write it down): {$password}");
        }

        if ($password === 'admin') {
            $this->command?->warn('⚠️  Default password "admin" — change it in Nova (top right → Update Password) right after you log in.');
        }
    }
}
