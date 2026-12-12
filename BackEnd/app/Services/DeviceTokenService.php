<?php

namespace App\Services;

use App\Models\User;
use App\Models\DeviceToken;
use Illuminate\Support\Facades\DB;

class DeviceTokenService
{
    public function register(User $user, array $data): void
    {
        DB::transaction(function () use ($user, $data) {

            // Remove the token if it belongs to another user.
            DeviceToken::where('token', $data['token'])
                ->where('user_id', '!=', $user->id)
                ->delete();

            // Create or update the user's device token.
            $user->deviceToken()->updateOrCreate(
                [],
                [
                    'token' => $data['token'],
                    'platform' => $data['platform'],
                    'last_used_at' => now(),
                ]
            );
        });
    }
}
