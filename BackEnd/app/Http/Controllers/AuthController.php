<?php

namespace App\Http\Controllers;

use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Requests\Auth\ResetPasswordRequest;
use App\Http\Requests\Auth\ForgotPasswordRequest;
use App\Http\Requests\Auth\ChangePasswordRequest;
use App\Http\Resources\UserResource;
use App\Services\AuthService;
use Illuminate\Http\Request;

class AuthController extends Controller
{
    public function __construct(
        protected AuthService $authService
    ) {}

    public function register(RegisterRequest $request)
    {
        $result = $this->authService->register(
            $request->validated()
        );

        return response()->json([
            'message' => 'Registration successful.',
            'user' => new UserResource($result['user']),
            'token' => $result['token'],
            'token_type' => 'Bearer',
        ], 201);
    }

    public function login(LoginRequest $request)
    {
        $result = $this->authService->login(
            $request->validated()
        );

        return response()->json([
            'message' => $result['message'] ?? 'Login successful.',
            'user' => new UserResource($result['user']),
            'token' => $result['token'],
            'token_type' => 'Bearer',
        ]);
    }

    public function loginAdmin(LoginRequest $request)
    {
        $result = $this->authService->loginAdmin(
            $request->validated()
        );

        return response()->json([
            'message' => 'Login successful.',
            'user' => $result['user'],
            'token' => $result['token'],
            'token_type' => 'Bearer',
        ]);
    }

    public function logout(Request $request)
    {
        $this->authService->logout($request->user());

        return response()->json([
            'message' => 'Logout successful.',
        ]);
    }

    public function me(Request $request)
    {
        $user = $this->authService->me($request->user());

        return response()->json([
            'user' => new UserResource($user),
        ]);
    }

    public function forgotPassword(ForgotPasswordRequest $request)
    {
        $this->authService->requestPasswordReset(
            $request->validated()['phone']
            );

        return response()->json([
            'message' => 'If the account exists, a verification code will be sent.',
        ]);
    }

    public function resendPasswordResetOtp(ForgotPasswordRequest $request)
    {
        $this->authService->resendPasswordResetOtp(
            $request->validated()['phone']
            );

        return response()->json([
            'message' => 'If the account exists, a verification code will be sent.',
        ]);
    }

    public function resetPassword(ResetPasswordRequest $request)
    {
        $this->authService->resetPassword(
            $request->validated()
        );

        return response()->json([
            'message' => 'Password reset successfully.',
        ]);
    }

    public function changePassword(ChangePasswordRequest $request)
    {
        $this->authService->changePassword(
            $request->user(), $request->validated()
        );

        return response()->json([
            'message' => 'Password changed successfully.',
        ]);
    }
}
