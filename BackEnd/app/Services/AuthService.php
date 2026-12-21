<?php

namespace App\Services;

use App\Enums\UserRole;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthService
{
    public function register(array $data): array
    {
        $user = User::create([
            'name'=> $data['name'],
            'username' => $data['username'],
            'phone' => $data['phone'],
            'password' => Hash::make($data['password']),
            'role' => UserRole::User,
        ]);



        $token = $user->createToken('library-app')->plainTextToken;

        return [
            'user' => $user,
            'token' => $token,
        ];
    }

    public function login(array $data): array
    {
        $user = User::where('phone', $data['login'])->orwhere('username',$data['login'])->first();

        if (!$user || !Hash::check($data['password'], $user->password ) || $user->role===UserRole::Admin) {
            throw ValidationException::withMessages([
                'phone' => ['phone or username or password is incorrect.'],
            ]);
        }

        $user->tokens()->delete();
        $token = $user->createToken('library-app')->plainTextToken;

        return [
            'user' => $user,
            'token' => $token,
        ];
    }

    public function loginAdmin(array $data): array
    {
        $user = User::where('phone', $data['login'])
            ->orWhere('username', $data['login'])
            ->first();

        if (
            !$user ||
            !Hash::check($data['password'], $user->password) ||
            $user->role !== UserRole::Admin
        ) {
            throw ValidationException::withMessages([
                'login' => ['phone or username or password is incorrect.'],
            ]);
        }

        $user->tokens()->delete();

        $token = $user->createToken('library-app')->plainTextToken;

        return [
            'user' => $user,
            'token' => $token,
        ];
    }

    public function logout(User $user): void
    {
        $user->deviceToken()->delete();
        $user->currentAccessToken()->delete();
    }

    public function me(User $user): User
    {
        return $user->load('wallet');
    }
}
