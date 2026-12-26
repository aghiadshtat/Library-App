<?php

namespace Database\Seeders;

use App\Enums\OrderStatus;
use App\Models\Book;
use App\Models\Order;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class OrderSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::query()
            ->where('username', 'sss')
            ->firstOrFail();

        $books = Book::query()
            ->orderBy('id')
            ->get();

        if ($books->count() < 2) {
            throw new RuntimeException(
                'At least two books are required before seeding orders.'
            );
        }

        $seededUserIds = User::query()
            ->whereIn('username', ['ismailhaider', 'sss'])
            ->pluck('id');

        DB::transaction(function () use ($user, $books, $seededUserIds): void {
            Order::query()
                ->whereIn('user_id', $seededUserIds)
                ->where('delivery_address', 'like', '[SEED]%')
                ->delete();

            $statuses = [
                OrderStatus::Preparing,
                OrderStatus::Preparing,
                OrderStatus::Preparing,
                OrderStatus::Preparing,
                OrderStatus::Sent,
                OrderStatus::Sent,
                OrderStatus::Sent,
                OrderStatus::Sent,
                OrderStatus::Received,
                OrderStatus::Received,
                OrderStatus::Received,
                OrderStatus::Received,
                OrderStatus::Returned,
                OrderStatus::Returned,
                OrderStatus::Returned,
                OrderStatus::Returned,
                OrderStatus::Canceled,
                OrderStatus::Canceled,
                OrderStatus::Canceled,
                OrderStatus::Canceled,
            ];

            foreach ($statuses as $index => $status) {
                $borrowDays = [3, 7, 10, 14, 30][$index % 5];
                $daysAgo = match ($status) {
                    OrderStatus::Preparing => $index % 4,
                    OrderStatus::Sent => 2 + ($index % 4),
                    OrderStatus::Received => 3 + ($index % 4),
                    OrderStatus::Returned => 20 + ($index % 10),
                    OrderStatus::Canceled => 1 + ($index % 5),
                };

                $createdAt = Carbon::now()
                    ->subDays($daysAgo)
                    ->subHours($index);
                $dueDate = $createdAt->copy()->addDays($borrowDays);
                $approvedAt = in_array($status, [
                    OrderStatus::Sent,
                    OrderStatus::Received,
                    OrderStatus::Returned,
                ], true)
                    ? $createdAt->copy()->addHours(2)
                    : null;
                $returnedAt = $status === OrderStatus::Returned
                    ? $dueDate->copy()->subDay()
                    : null;

                $firstBook = $books[$index % $books->count()];
                $secondBook = $books[($index + 1) % $books->count()];
                $firstPrice = (float) $firstBook->rent_price;
                $secondPrice = (float) $secondBook->rent_price;
                $totalPrice = $firstPrice + $secondPrice;
                $paidAmount = match ($status) {
                    OrderStatus::Preparing,
                    OrderStatus::Canceled => 0,

                    OrderStatus::Sent,
                    OrderStatus::Received,
                    OrderStatus::Returned => $totalPrice,
                };
                $order = Order::create([
                    'user_id' => $user->id,
                    'status' => $status,
                    'total_price' => $totalPrice,
                    'paid_amount' => $paidAmount,
                    'due_date' => $status === OrderStatus::Canceled || $status === OrderStatus::Preparing
                        ? null
                        : $dueDate->toDateString(),
                    'borrow_days' => $borrowDays,
                    'approved_at' => $approvedAt,
                    'returned_at' => $returnedAt,
                    'delivery_address' => '[SEED] Damascus - University Street, Building ' . ($index + 1),
                    'created_at' => $createdAt,
                    'updated_at' => $createdAt,
                ]);

                $order->orderItems()->createMany([
                    [
                        'book_id' => $firstBook->id,
                        'quantity' => 1,
                        'item_price' => $firstPrice,
                    ],
                    [
                        'book_id' => $secondBook->id,
                        'quantity' => 1,
                        'item_price' => $secondPrice,
                    ],
                ]);
            }
        });
    }
}
