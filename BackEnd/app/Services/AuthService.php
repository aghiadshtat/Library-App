<?php

namespace App\Services;

use App\Enums\UserRole;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthService
{
    public function __construct(
        protected OtpService $otpService
    ) {}
    public function register(array $data): array
    {
        $user = User::create([
            'name' => $data['name'],
            'username' => $data['username'],
            'phone' => $data['phone'],
            'password' => $data['password'],
            'role' => UserRole::User,
        ]);



        $token = $user->createToken('library-app')->plainTextToken;

            try {
                $this->otpService->sendInitial($user, 'registration');
            } catch (\Throwable $e) {
                report($e);
            }

        return [
            'user' => $user,
            'token' => $token,
        ];
    }

    public function login(array $data): array
    {
        $user = User::where('phone', $data['login'])->orwhere('username',$data['login'])->first();

        if (!$user || !Hash::check($data['password'], $user->password)) {
            throw ValidationException::withMessages([
                'login' => ['Invalid credentials.'],
            ]);
        }

        if ($user->role === UserRole::Admin) {
            throw ValidationException::withMessages([
                'login' => ['Please use the admin login endpoint.'],
            ]);
        }

        $user->deviceToken()->delete();
        $user->tokens()->delete();
        $token = $user->createToken('library-app')->plainTextToken;

        if (!$user->phone_verified_at) {
            try {
                $this->otpService->resend($user, 'registration');
            } catch (ValidationException $e) {
                // The user can still use the existing OTP.
                // Do not block login because of resend limits.
            }

            return [
                'message' => 'Your phone number is not verified. Please verify it.',
                'user' => $user,
                'token' => $token,
                'phone_verified' => false,
            ];
        }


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
        $user->deviceToken()->delete();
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
