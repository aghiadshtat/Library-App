<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Models\Book;
use App\Models\Order;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderService
{
    public function createOrder(User $user, array $data): Order
    {
        return DB::transaction(function () use ($user, $data) {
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
    }
}
