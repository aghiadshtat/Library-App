<?php

namespace App\Services;

use App\Enums\UserRole;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;
use Illuminate\Http\JsonResponse;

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

    public function requestPasswordReset(string $phone): void
    {
        $user = User::where('phone', $phone)->first();

        if (!$user || $user->role === UserRole::Admin) {
            return;
        }

        try {
            $this->otpService->sendInitial($user, 'password_reset');
        } catch (ValidationException $e) {
            // OTP sending is rate-limited.
        } catch (\Throwable $e) {
            report($e);
        }
    }

    public function resendPasswordResetOtp(string $phone): void
    {
        $user = User::where('phone', $phone)->first();

        if (!$user || $user->role === UserRole::Admin) {
            return;
        }

        try {
            $this->otpService->resend($user, 'password_reset');
        } catch (ValidationException $e) {
            // Rate limit reached. Keep the response generic.
        } catch (\Throwable $e) {
            report($e);
        }
    }
    
    public function resetPassword(array $data): void
    {
        $user = User::where('phone', $data['phone'])->first();

        if (!$user || $user->role === UserRole::Admin) {
            throw ValidationException::withMessages([
                'otp' => ['Invalid or expired OTP.'],
            ]);
        }

        $this->otpService->verify(
            $user,
            'password_reset',
            $data['otp']
        );

        $user->update(['password' => $data['password']]);
    }

    public function changePassword(User $user, array $data): void
    {
        if (!Hash::check($data['current_password'], $user->password)) {
            throw ValidationException::withMessages([
                'current_password' => ['The current password is incorrect.'],
            ]);
        }

        $user->update(['password' => $data['new_password']]);
    }

}
