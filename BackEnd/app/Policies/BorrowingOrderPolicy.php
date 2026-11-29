<?php

namespace App\Policies;

use App\Enums\UserRole;
use App\Models\BorrowingOrder;
use App\Models\User;

class BorrowingOrderPolicy
{
    // 4. Admin or the owner: Get one borrowing order
    public function view(User $user, BorrowingOrder $borrowingOrder): bool
    {
        return $user->role === UserRole::Admin
            || $user->id === $borrowingOrder->user_id;
    }
}
