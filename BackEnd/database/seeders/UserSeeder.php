<?php

namespace Database\Seeders;

use App\Enums\UserRole;
use App\Models\User;
use Illuminate\Database\Seeder;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['username' => 'aghiadshtat'],
            [
                'name' => 'Aghiad Shtat',
                'phone' => '+963998564347',
                'role' => UserRole::Admin,
                'phone_verified_at' => now(),
                'password' => '123456789',
            ]
        );

        User::updateOrCreate(
            ['username' => 'aaa'],
            [
                'name' => 'aaa',
                'phone' => '+963998564348',
                'role' => UserRole::Admin,
                'phone_verified_at' => now(),
                'password' => '12121212',
            ]
        );

        User::updateOrCreate(
            ['username' => 'ismailhaider'],
            [
                'name' => 'ismail haider',
                'phone' => '+963936703719',
                'role' => UserRole::User,
                'phone_verified_at' => now(),
                'password' => '123456789',
            ]
        );

        User::updateOrCreate(
            ['username' => 'sss'],
            [
                'name' => 'sss',
                'phone' => '+963999999999',
                'role' => UserRole::User,
                'phone_verified_at' => now(),
                'password' => '12121212',
            ]
        );
    }
}
