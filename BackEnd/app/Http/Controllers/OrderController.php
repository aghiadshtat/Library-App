<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\User;
use App\Http\Requests\StoreOrderRequest;
use Illuminate\Http\Request;
use App\Services\OrderService;
use App\Http\Resources\OrderResource;

class OrderController extends Controller
{
    public function __construct(
        private OrderService $orderService,
    ) {}

    // Get all borrowing orders (Admin only)
    public function index()
    {
        return Order::with([
            'user',
            'orderItems.book',
        ])
            ->latest()
            ->paginate(10);
    }

    // Create a borrowing order (We will implement this later)
    public function store(StoreOrderRequest $request)
    {
        $order = $this->orderService->createOrder(
            $request->user(),
            $request->validated()
        );

        return new OrderResource($order);
    }

    public function getMyOrders(Request $request)
    {
        $user = $request->user();

        return $user->orders()
            ->with('orderItems.book')
            ->latest()
            ->paginate(10);
    }

    // Get borrowing orders for a specific user
    public function getUserOrders(User $user)
    {
        return $user->orders()
            ->with('orderItems.book')
            ->latest()
            ->paginate(10);
    }

    public function send(Order $order)
    {
        $order = $this->orderService->sendOrder($order);
        return new OrderResource($order);
    }

    public function receive(Order $order)
    {
        $order = $this->orderService->receiveOrder($order);

        return new OrderResource($order);
    }
    public function returnOrder(Order $order)
    {
        $order = $this->orderService->returnOrder($order);

        return new OrderResource($order);
    }
    public function cancel(Order $order)
    {
        $order = $this->orderService->cancelOrder($order);

        return new OrderResource($order);
    }




    // Get one borrowing order
    public function show(Order $order)
    {
        return $order->load([
            'user',
            'orderItems.book',
        ]);
    }
}
