<?php

namespace App\Policies;

use App\Enums\UserRole;
use App\Models\Order;
use App\Models\User;

class OrderPolicy
{
    // 4. Admin or the owner: Get one borrowing order
    public function view(User $user, Order $order): bool
    {
        return $user->role === UserRole::Admin
            || $user->id === $order->user_id;
    }
    public function cancel(User $user, Order $order): bool
    {
        return $user->role === UserRole::Admin
            || $order->user_id === $user->id;
    }
}
