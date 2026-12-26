<?php

namespace App\Http\Controllers;

use App\Http\Requests\FilterAdminOrdersRequest;
use App\Http\Requests\FilterMyOrdersRequest;
use App\Models\Order;
use App\Models\User;
use App\Http\Requests\StoreOrderRequest;
use App\Services\OrderService;
use App\Http\Resources\OrderResource;

class OrderController extends Controller
{
    public function __construct(
        private OrderService $orderService,
    ) {}

    public function index(FilterAdminOrdersRequest $request)
    {
        return OrderResource::collection(
            $this->orderService->getAllOrders(
                $request->validated()
            )
        );
    }

    public function store(StoreOrderRequest $request)
    {
        $order = $this->orderService->createOrder(
            $request->user(),
            $request->validated()
        );

        return new OrderResource($order);
    }

    public function getMyOrders(FilterMyOrdersRequest $request)
    {
        return OrderResource::collection(
            $this->orderService->getUserOrders(
                $request->user(),
                $request->validated()
            )
        );
    }

    public function getUserOrders(User $user)
    {
        $orders = $user->orders()
            ->with('orderItems.book')
            ->latest()
            ->paginate(30);

        return OrderResource::collection($orders);
    }

    public function send(Order $order)
    {
        return new OrderResource(
            $this->orderService->sendOrder($order)
        );
    }

    public function receive(Order $order)
    {
        return new OrderResource(
            $this->orderService->receiveOrder($order)
        );
    }

    public function returnOrder(Order $order)
    {
        return new OrderResource(
            $this->orderService->returnOrder($order)
        );
    }

    public function cancel(Order $order)
    {
        return new OrderResource(
            $this->orderService->cancelOrder($order)
        );
    }

    public function show(Order $order)
    {
        return new OrderResource(
            $order->load([
                'user',
                'orderItems.book',
            ])
        );
    }
}
