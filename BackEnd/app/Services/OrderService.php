<?php
namespace App\Services;

use App\Models\User;
use App\Enums\OrderStatus;
use App\Models\Order;
use App\Models\OrderItem;
use App\Enums\UserRole;
use Illuminate\Auth\AuthenticationException;

class OrderService
{
    public function createOrder(User $user,array $validatedData)
    {
        if ($user->role !== UserRole::User) {
            throw new AuthenticationException('Unauthenticated.');
        }


        return 'order';
    }
}
