<?php

namespace Database\Seeders;
use App\Enums\UserRole;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // User::factory(10)->create();

        User::factory()->create([
            'name'=>'Aghiad Shtat',
            'username' => 'aghiadshtat',
            'phone' => '0998564347',
            'role' => UserRole::Admin,
            'phone_verified_at' => now(),
            'password' => "123456789"
        ]);
    }
}
