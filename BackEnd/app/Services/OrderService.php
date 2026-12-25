<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Models\Book;
use App\Models\Order;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Log;
use Throwable;

class OrderService
{
    public function __construct(
    private NotificationService $notificationService
    ) {}

public function createOrder(User $user, array $data): Order
{
    $order = DB::transaction(function () use ($user, $data) {

        if ($data['address_type'] === 'saved') {
            if (empty($user->address)) {
                throw ValidationException::withMessages([
                    'address_type' => 'You do not have a saved address.',
                ]);
            }

            $deliveryAddress = $user->address;
        } else {
            $deliveryAddress = $data['delivery_address'];

            if ($data['save_address']) {
                $user->update([
                    'address' => $deliveryAddress,
                ]);
            }
        }

        $items = [];
        $totalPrice = 0;

        foreach ($data['items'] as $item) {
            $book = Book::findOrFail($item['book_id']);
            $quantity = $item['quantity'];

            if ($book->available_copies < $quantity) {
                throw ValidationException::withMessages([
                    'items' => "Not enough available copies for book: {$book->title_en}",
                ]);
            }

            $unitPrice = $book->rent_price;
            $totalPrice += $unitPrice * $quantity;

            $items[] = [
                'book_id' => $book->id,
                'quantity' => $quantity,
                'item_price' => $unitPrice,
            ];
        }

        $wallet = $user->wallet;

        if (!$wallet || $wallet->balance < $totalPrice) {
            throw ValidationException::withMessages([
                'wallet' => 'Insufficient wallet balance.',
            ]);
        }

        $order = Order::create([
            'user_id' => $user->id,
            'status' => OrderStatus::Preparing,
            'total_price' => $totalPrice,
            'borrow_days' => $data['borrow_days'],
            'due_date' => null,
            'delivery_address' => $deliveryAddress,
        ]);

        $order->orderItems()->createMany($items);

        return $order->load('orderItems.book');
    });

    try {
        $this->notificationService->sendToAllAdmins(
            'New Borrowing Order',
            'A new borrowing order has been created.',
            [
                'type' => 'order_created',
                'order_id' => (string) $order->id,
            ]
        );
    } catch (Throwable $e) {
        Log::error(
            'Failed to send new order notification.',
            [
                'order_id' => $order->id,
                'error' => $e->getMessage(),
            ]
        );
    }

    return $order;
}


    public function sendOrder(Order $order): Order
    {
        $order = DB::transaction(function () use ($order) {

            $order = Order::whereKey($order->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($order->status !== OrderStatus::Preparing) {
                throw ValidationException::withMessages([
                    'status' => 'Only preparing orders can be sent.',
                ]);
            }

            $user = $order->user;

            $wallet = $user->wallet()
                ->lockForUpdate()
                ->first();

            if (!$wallet) {
                throw ValidationException::withMessages([
                    'wallet' => 'User wallet not found.',
                ]);
            }

            $orderItems = $order->orderItems()
                ->orderBy('book_id')
                ->get();

            $books = [];

            foreach ($orderItems as $item) {
                $book = Book::whereKey($item->book_id)
                    ->lockForUpdate()
                    ->firstOrFail();

                if ($book->available_copies < $item->quantity) {
                    throw ValidationException::withMessages([
                        'items' => "Not enough available copies for book: {$book->title_en}",
                    ]);
                }

                $books[] = [
                    'book' => $book,
                    'quantity' => $item->quantity,
                ];
            }

            $availableBalance = max((float) $wallet->balance, 0);

            $paidAmount = min(
                $availableBalance,
                (float) $order->total_price
            );

            $wallet->decrement('balance', $order->total_price);

            foreach ($books as $entry) {
                $entry['book']->decrement(
                    'available_copies',
                    $entry['quantity']
                );
            }

            $order->update([
                'status' => OrderStatus::Sent,
                'approved_at' => now(),
                'due_date' => now()->addDays($order->borrow_days),
                'paid_amount' => $paidAmount,
            ]);

            return $order->refresh()->load('orderItems.book');
        });

        $this->notifyOrderStatusChangedSafely($order);
        return $order;
    }
    public function receiveOrder(Order $order): Order
    {
        $order = DB::transaction(function () use ($order) {

            $order = Order::whereKey($order->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($order->status !== OrderStatus::Sent) {
                throw ValidationException::withMessages([
                    'status' => 'Only sent orders can be marked as received.',
                ]);
            }

            $order->update([
                'status' => OrderStatus::Received,
            ]);

            return $order->refresh()->load('orderItems.book');
        });

        $this->notifyOrderStatusChangedSafely($order);
        return $order;
    }
    public function returnOrder(Order $order): Order
    {
        $order = DB::transaction(function () use ($order) {

            $order = Order::whereKey($order->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($order->status !== OrderStatus::Received) {
                throw ValidationException::withMessages([
                    'status' => 'Only received orders can be returned.',
                ]);
            }

            $orderItems = $order->orderItems()
                ->orderBy('book_id')
                ->get();

            if ($orderItems->isEmpty()) {
                throw ValidationException::withMessages([
                    'items' => 'This order has no items to return.',
                ]);
            }

            foreach ($orderItems as $item) {

                $book = Book::whereKey($item->book_id)
                    ->lockForUpdate()
                    ->firstOrFail();

                $book->increment(
                    'available_copies',
                    $item->quantity
                );
            }

            $order->update([
                'status' => OrderStatus::Returned,
                'returned_at' => now(),
            ]);

            return $order->refresh()->load('orderItems.book');
        });

        $this->notifyOrderStatusChangedSafely($order);
        return $order;
    }
    public function cancelOrder(Order $order): Order
    {
        $order = DB::transaction(function () use ($order) {

            $order = Order::whereKey($order->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($order->status !== OrderStatus::Preparing) {
                throw ValidationException::withMessages([
                    'status' => 'Only preparing orders can be canceled.',
                ]);
            }

            $order->update([
                'status' => OrderStatus::Canceled,
            ]);

            return $order->refresh()->load('orderItems.book');
        });

        $this->notifyOrderStatusChangedSafely($order);
        return $order;
    }

    public function getUserOrders(User $user, array $filters)
    {
        return $user->orders()
            ->with('orderItems.book')
            ->when(
                $filters['from'] ?? null,
                fn ($query, $from) => $query->where(
                    'created_at',
                    '>=',
                    Carbon::parse($from)->startOfDay()
                )
            )
            ->when(
                $filters['to'] ?? null,
                fn ($query, $to) => $query->where(
                    'created_at',
                    '<=',
                    Carbon::parse($to)->endOfDay()
                )
            )
            ->when(
                $filters['status'] ?? null,
                fn ($query, $status) => $query->where('status', $status)
            )
            ->latest()
            ->paginate(10);
    }
    public function getAllOrders(array $filters)
    {
        return Order::query()
            ->with([
                'user',
                'orderItems.book',
            ])
            ->when(
                $filters['from'] ?? null,
                fn ($query, $from) => $query->where(
                    'approved_at',
                    '>=',
                    Carbon::parse($from)->startOfDay()
                )
            )
            ->when(
                $filters['to'] ?? null,
                fn ($query, $to) => $query->where(
                    'approved_at',
                    '<=',
                    Carbon::parse($to)->endOfDay()
                )
            )
            ->latest()
            ->when(
                $filters['status'] ?? null,
                fn ($query, $status) => $query->where('status', $status)
            )
            ->paginate(10);
    }

    private function notifyOrderStatusChangedSafely(Order $order): void
    {
        try {
            $this->notificationService->notifyOrderStatusChanged($order);
        } catch (Throwable $e) {
            Log::error('Failed to send order status notification.', [
                'order_id' => $order->id,
                'status' => $order->status->value,
                'error' => $e->getMessage(),
            ]);
        }
    }

}
