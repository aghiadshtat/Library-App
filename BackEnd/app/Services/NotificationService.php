<?php

namespace App\Services;

use App\Enums\UserRole;
use App\Models\User;
use Kreait\Firebase\Contract\Messaging;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification as FirebaseNotification;
use App\Models\Notification as NotificationModel;
use App\Models\Order;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

class NotificationService
{
    public function __construct(
        private Messaging $messaging
    ) {}

    public function sendToUser(
        User $user,
        string $title,
        string $body,
        array $data = []
    ): bool {

        $user->notifications()->create([
            'title' => $title,
            'body' => $body,
            'data' => $data,
        ]);

        $token = $user->deviceToken?->token;

        if (!$token) {
            return false;
        }

        $message = CloudMessage::new()
            ->withToken($token)
            ->withNotification(
                FirebaseNotification::create($title, $body)
            )
            ->withData(
                array_map('strval', $data)
            );

        $this->messaging->send($message);

        return true;
    }
    public function notifyOrderStatusChanged(Order $order): void
    {
        $notification = match ($order->status->value) {
            'sent' => [
                'title' => 'Order Shipped',
                'body' => 'Your order is on its way to you.',
            ],

            'received' => [
                'title' => 'Order Received',
                'body' => 'Your order receipt has been confirmed.',
            ],

            'returned' => [
                'title' => 'Order Returned',
                'body' => 'Your books have been successfully returned.',
            ],

            'canceled' => [
                'title' => 'Order Canceled',
                'body' => 'Your borrowing order has been canceled.',
            ],

            default => null,
        };

        if (!$notification) {
            return;
        }

        $this->sendToUser(
            $order->user,
            $notification['title'],
            $notification['body'],
            [
                'type' => 'order has been '.$order->status->value.'.',
                'order_id' => (string) $order->id,
            ]
        );
    }


    public function sendToAllAdmins(
        string $title,
        string $body,
        array $data = []
    ): void {
        User::query()
            ->where('role', UserRole::Admin)
            ->with('deviceToken')
            ->each(function (User $admin) use ($title, $body, $data) {
                $this->sendToUser(
                    $admin,
                    $title,
                    $body,
                    $data
                );
            });
    }

    public function getUserNotifications(User $user): LengthAwarePaginator
    {
        return $user->notifications()
            ->latest()
            ->paginate(10);
    }

    public function getUnreadCount(User $user): int
    {
        return $user->notifications()
            ->whereNull('read_at')
            ->count();
    }

    public function markAsRead(User $user, int $notificationId): NotificationModel
    {
        $notification = $user->notifications()
            ->findOrFail($notificationId);

        if ($notification->read_at === null) {
            $notification->update([
                'read_at' => now(),
            ]);
        }

        return $notification;
    }

    public function markAllAsRead(User $user): int
    {
        return $user->notifications()
            ->whereNull('read_at')
            ->update([
                'read_at' => now(),
            ]);
    }

}
