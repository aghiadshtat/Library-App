<?php

namespace Database\Seeders;
use App\Enums\UserRole;

use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // User::factory(10)->create();

        User::create([
            'name'=>'Aghiad Shtat',
            'username' => 'aghiadshtat',
            'phone' => '0998564347',
            'role' => UserRole::Admin,
            'phone_verified_at' => now(),
            'password' => "123456789"
        ]);
        User::create([
            'name'=>'ismail haider',
            'username' => 'ismailhaider',
            'phone' => '0999999999',
            'role' => UserRole::User,
            'phone_verified_at' => now(),
            'password' => "123456789"
        ]);
        #Added by Rabie
        $this->call([
    CategorySeeder::class,
        ]);
    }
}
