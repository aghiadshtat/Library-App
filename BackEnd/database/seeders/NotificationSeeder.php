<?php

namespace Database\Seeders;

use App\Models\Notification;
use App\Models\Order;
use App\Models\User;
use Illuminate\Database\Seeder;
use RuntimeException;

class NotificationSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::query()
            ->where('username', 'sss')
            ->firstOrFail();

        $orders = Order::query()
            ->where('user_id', $user->id)
            ->where('delivery_address', 'like', '[SEED]%')
            ->orderBy('id')
            ->get();

        if ($orders->isEmpty()) {
            throw new RuntimeException(
                'Seeded orders are required before seeding notifications.'
            );
        }

        $notifications = [
            [
                'title' => 'Order submitted',
                'body' => 'Your borrowing request is being prepared.',
                'data' => [
                    'type' => 'order_created',
                    'order_id' => (string) $orders[0]->id,
                ],
            ],
            [
                'title' => 'Order sent',
                'body' => 'Your borrowing order has been sent.',
                'data' => [
                    'type' => 'order_sent',
                    'order_id' => (string) $orders[4]->id,
                ],
            ],
            [
                'title' => 'Book return complete',
                'body' => 'Your returned books have been checked in.',
                'data' => [
                    'type' => 'order_returned',
                    'order_id' => (string) $orders[12]->id,
                ],
            ],
        ];

        foreach ($notifications as $notificationData) {
            Notification::updateOrCreate(
                [
                    'user_id' => $user->id,
                    'title' => $notificationData['title'],
                ],
                [
                    'body' => $notificationData['body'],
                    'data' => $notificationData['data'],
                    'read_at' => null,
                ]
            );
        }
    }
}
