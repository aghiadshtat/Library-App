<?php

namespace App\Http\Controllers;

use App\Enums\UserRole;
use App\Services\OtpService;
use Illuminate\Http\Request;

class OtpController extends Controller
{
    public function __construct(
        protected OtpService $otpService
    ) {}

    public function verify(Request $request)
    {
        $request->validate([
            'otp' => ['required', 'digits:6'],
        ]);

        $user = $request->user();

        if ($user->role === UserRole::Admin) {
            return response()->json([
                'message' => 'Admins do not need phone verification.',
            ], 403);
        }

        if ($user->phone_verified_at) {
            return response()->json([
                'message' => 'Phone number is already verified.',
            ]);
        }

        $this->otpService->verify($user,'registration',$request->otp);

        $user->update(['phone_verified_at' => now(),]);

        return response()->json([
            'message' => 'Phone number verified successfully.',
        ]);
    }

    public function resend(Request $request)
    {
        $user = $request->user();

        if ($user->role === UserRole::Admin) {
            return response()->json([
                'message' => 'Admins do not need phone verification.',
            ], 403);
        }

        if ($user->phone_verified_at) {
            return response()->json([
                'message' => 'Phone number is already verified.',
            ], 422);
        }

        $this->otpService->resend($user, 'registration');

        return response()->json([
            'message' => 'OTP sent successfully.',
        ]);
    }
}
