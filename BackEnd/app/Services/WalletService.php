<?php

namespace App\Services;

use App\Models\User;
use App\Models\Wallet;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class WalletService
{
    public function addFunds(User $user, float $amount): Wallet
    {
        return DB::transaction(function () use ($user, $amount) {

            $wallet = $user->wallet()
                ->lockForUpdate()
                ->firstOrFail();

            $currentBalance = $wallet->balance;

            if ($currentBalance + $amount > 99_999_999.99) {
                throw ValidationException::withMessages([
                    'amount' => 'The wallet balance cannot exceed 99,999,999.99.',
                ]);
            }

            $wallet->increment('balance', $amount);

            return $wallet->refresh();
        });
    }
}
