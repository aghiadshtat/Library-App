<?php

namespace App\Services;

use App\Enums\OrderStatus;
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

            $remainingAmount = $amount;

            $orders = $user->orders()
                ->whereIn('status', [
                    OrderStatus::Sent,
                    OrderStatus::Received,
                    OrderStatus::Returned,
                ])
                ->whereColumn('paid_amount', '<', 'total_price')
                ->orderBy('approved_at')
                ->orderBy('id')
                ->lockForUpdate()
                ->get();

            foreach ($orders as $order) {
                if ($remainingAmount <= 0) {
                    break;
                }

                $unpaidAmount = $order->total_price - $order->paid_amount;

                $payment = min($remainingAmount, $unpaidAmount);

                $order->increment('paid_amount', $payment);

                $remainingAmount -= $payment;
            }

            return $wallet->refresh();
        });
    }
}
