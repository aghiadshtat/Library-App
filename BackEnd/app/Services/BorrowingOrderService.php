<?php
namespace App\Services;

use App\Models\User;
use App\Enums\OrderStatus;
use App\Models\BorrowingOrder;
use App\Models\BorrowingItem;
use App\Enums\UserRole;
use Illuminate\Auth\AuthenticationException;

class BorrowingOrderService
{
    public function createOrder(User $user,array $validatedData)
    {
        if ($user->role !== UserRole::User) {
            throw new AuthenticationException('Unauthenticated.');
        }


        return 'order';
    }
}
