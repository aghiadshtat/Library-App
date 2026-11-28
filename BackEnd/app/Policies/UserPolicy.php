<?php

namespace App\Policies;

use App\Enums\UserRole;
use App\Models\BorrowingOrder;
use App\Models\User;

class UserPolicy
{

    // 3. Admin or the owner: Get orders for a specific user
    public function viewUserOrders(User $user, User $targetUser): bool
    {
        return $user->role === UserRole::Admin
            || $user->id === $targetUser->id;
    }
}
