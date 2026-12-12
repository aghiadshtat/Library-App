<?php

namespace App\Console\Commands;

use App\Enums\OrderStatus;
use App\Models\Order;
use App\Services\NotificationService;
use Illuminate\Console\Command;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Log;
use Throwable;

class SendReturnReminders extends Command
{
    protected $signature = 'orders:send-return-reminders';

    protected $description = 'Send return reminders one day before the due date';

    public function handle(NotificationService $notificationService): int
    {
        $tomorrow = Carbon::tomorrow()->toDateString();

        Order::query()
            ->whereDate('due_date', $tomorrow)
            ->whereNull('reminder_sent_at')
            ->whereIn('status', [
                OrderStatus::Sent->value,
                OrderStatus::Received->value,
            ])
            ->with('user.deviceToken')
            ->chunkById(100, function ($orders) use ($notificationService) {

                foreach ($orders as $order) {
                    try {
                        $sent = $notificationService->sendToUser(
                            $order->user,
                            'Return Reminder',
                            'Your borrowed books are due tomorrow.',
                            [
                                'type' => 'return_reminder',
                                'order_id' => (string) $order->id,
                            ]
                        );

                        if ($sent) {
                            $order->update([
                                'reminder_sent_at' => now(),
                            ]);
                        }
                    } catch (Throwable $e) {
                        Log::error('Failed to send return reminder.', [
                            'order_id' => $order->id,
                            'error' => $e->getMessage(),
                        ]);
                    }
                }
            });

        $this->info('Return reminders processed successfully.');

        return self::SUCCESS;
    }
}
