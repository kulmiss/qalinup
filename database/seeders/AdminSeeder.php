<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * The Nova admin account (log in at /admin).
 *
 * Reads ADMIN_EMAIL, ADMIN_PASSWORD and ADMIN_NAME from .env; asks for
 * them when they're missing. Skips if an admin already exists.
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

        $email    = env('ADMIN_EMAIL') ?: $this->command?->ask('Admin email');
        $password = env('ADMIN_PASSWORD') ?: $this->command?->secret('Admin password (8+ characters)');
        $name     = env('ADMIN_NAME') ?: 'Admin';

        if (!$email || !$password || strlen($password) < 8) {
            $this->command?->error('Admin not created: set ADMIN_EMAIL and ADMIN_PASSWORD (8+ characters) in .env and run AdminSeeder.');

            return;
        }

        $user = User::firstOrNew(['email' => strtolower(trim($email))]);
        $user->forceFill([
            'name'     => $name,
            'password' => Hash::make($password),
            'uid'      => $user->uid ?? 'admin_' . Str::lower(Str::random(12)),
            'status'   => true,
            'is_admin' => true,
        ])->save();

        $this->command?->info("Admin: {$user->email} (id {$user->id}).");
    }
}
