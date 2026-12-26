<?php

namespace App\Services;

use App\Models\OtpCode;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\ValidationException;

class OtpService
{
    public function __construct(
        protected TextBeeService $textBeeService
    ) {}


    public function sendInitial(User $user, string $purpose): void
    {
        $this->ensureCanSendInitial($user, $purpose);

        $this->createAndSend($user, $purpose);

        $key = "otp-initial:{$user->phone}:{$purpose}";
        $cooldownKey = "otp-cooldown:{$user->id}:{$purpose}";

        RateLimiter::hit($cooldownKey, 60);
        RateLimiter::hit($key, 3600);
    }

    public function resend(User $user, string $purpose): void
    {
        $this->ensureCanResend($user, $purpose);

        $this->createAndSend($user, $purpose);

        $cooldownKey = "otp-cooldown:{$user->id}:{$purpose}";
        $hourlyKey = "otp-hourly:{$user->id}:{$purpose}";

        RateLimiter::hit($cooldownKey, 60);
        RateLimiter::hit($hourlyKey, 3600);
    }

    private function ensureCanSendInitial(User $user,string $purpose): void {
        $key = "otp-initial:{$user->phone}:{$purpose}";

        if (RateLimiter::tooManyAttempts($key, 1)) {
            throw ValidationException::withMessages([
                'otp' => ['An OTP has already been sent. Try again later.'],
            ]);
        }
    }

    private function ensureCanResend(User $user,string $purpose): void {
        $cooldownKey = "otp-cooldown:{$user->id}:{$purpose}";
        $hourlyKey = "otp-hourly:{$user->id}:{$purpose}";

        if (RateLimiter::tooManyAttempts($hourlyKey, 3)) {
            throw ValidationException::withMessages([
                'otp' => ['Maximum resend limit reached. Try again later.'],
            ]);
        }

        if (RateLimiter::tooManyAttempts($cooldownKey, 1)) {
            throw ValidationException::withMessages([
                'otp' => ['Please wait 60 seconds before requesting another OTP.'],
            ]);
        }
    }

    private function createAndSend(User $user,string $purpose): void {
        $otp = (string) random_int(100000, 999999);

        $code = OtpCode::create([
            'user_id' => $user->id,
            'phone' => $user->phone,
            'purpose' => $purpose,
            'otp_hash' => Hash::make($otp),
            'expires_at' => now()->addMinutes(5),
        ]);

        try {
            $this->textBeeService->sendSms(
                $user->phone,
                "Your verification code is: {$otp}"
            );
        } catch (\Throwable $e) {
            $code->delete();
            throw $e;
        }

        // Invalidate previous OTPs after successful delivery.
        OtpCode::where('user_id', $user->id)
            ->where('purpose', $purpose)
            ->where('id', '!=', $code->id)
            ->delete();
    }


    public function verify(User $user,string $purpose,string $otp): void {
        $code = OtpCode::where('user_id', $user->id)
            ->where('purpose', $purpose)
            ->latest()
            ->first();

        if (
            !$code ||
            $code->expires_at->isPast() ||
            $code->attempts >= 5
        ) {
            throw ValidationException::withMessages([
                'otp' => ['Invalid or expired OTP.'],
            ]);
        }

        if (!Hash::check($otp, $code->otp_hash)) {
            $code->increment('attempts');

            throw ValidationException::withMessages([
                'otp' => ['Invalid or expired OTP.'],
            ]);
        }

        $code->delete();
    }
}
