<?php

namespace App\Http\Controllers;

use App\Enums\UserRole;
use App\Models\BorrowingOrder;
use App\Models\User;
use App\Policies\BorrowingOrderPolicy;
use Illuminate\Http\Request;

class BorrowingOrderController extends Controller
{
    // Get all borrowing orders (Admin only)
    public function index()
    {
        return BorrowingOrder::with([
            'user',
            'borrowingItems.book',
        ])
            ->latest()
            ->paginate(10);
    }

    // Create a borrowing order (We will implement this later)
    public function store(Request $request)
    {
        //
    }

    public function getMyOrders(Request $request)
    {
        $user = $request->user();

        return $user->borrowingOrders()
            ->with('borrowingItems.book')
            ->latest()
            ->paginate(10);
    }

    // Get borrowing orders for a specific user
    public function getUserOrders(User $user)
    {
        return $user->borrowingOrders()
            ->with('borrowingItems.book')
            ->latest()
            ->paginate(10);
    }




    // Get one borrowing order
    public function show(BorrowingOrder $borrowingOrder)
    {
        return $borrowingOrder->load([
            'user',
            'borrowingItems.book',
        ]);
    }
}
