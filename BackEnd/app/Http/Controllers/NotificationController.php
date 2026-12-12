<?php

namespace App\Http\Controllers;

use App\Services\NotificationService;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function __construct(
        private NotificationService $notificationService
    ) {}

    public function index(Request $request)
    {
        return response()->json(
            $this->notificationService->getUserNotifications(
                $request->user()
            )
        );
    }

    public function unreadCount(Request $request)
    {
        return response()->json([
            'unread_count' => $this->notificationService
                ->getUnreadCount($request->user()),
        ]);
    }

    public function markAsRead(Request $request, int $id)
    {
        $this->notificationService->markAsRead(
            $request->user(),
            $id
        );

        return response()->json([
            'message' => 'Notification marked as read.',
        ]);
    }

    public function markAllAsRead(Request $request)
    {
        $this->notificationService->markAllAsRead(
            $request->user()
        );

        return response()->json([
            'message' => 'All notifications marked as read.',
        ]);
    }
}
