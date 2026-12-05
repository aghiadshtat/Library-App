<?php

namespace App\Http\Controllers;

use App\Models\BorrowingOrder;
use App\Models\User;
use App\Http\Requests\StoreBorrowingOrderRequest;
use Illuminate\Http\Request;
use App\Services\BorrowingOrderService;
use App\Http\Resources\BorrowingOrderResource;

class BorrowingOrderController extends Controller
{
    public function __construct(
        private BorrowingOrderService $borrowingOrderService,
    ) {}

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
    public function store(StoreBorrowingOrderRequest $request)
    {
        $order = $this->borrowingOrderService->createOrder(
            $request->user(),
            $request->validated()
        );

        return new BorrowingOrderResource($order);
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
