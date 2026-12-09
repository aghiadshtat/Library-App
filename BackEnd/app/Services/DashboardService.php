<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Enums\UserRole;
use App\Models\Book;
use App\Models\User;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class DashboardService
{
    public function getStatistics(): array
    {
        $now = now();

        $thisMonthStart = $now->copy()->startOfMonth();
        $thisMonthEnd = $now->copy()->endOfMonth();

        $lastMonthStart = $now->copy()
            ->subMonthNoOverflow()
            ->startOfMonth();

        $lastMonthEnd = $now->copy()
            ->subMonthNoOverflow()
            ->endOfMonth();

        return [
            'total_users' => $this->getTotalUsers(),

            'total_books' => $this->getTotalBooks(),
            
            'currently_borrowed_books' => $this->getCurrentlyBorrowedCopies(),


            'borrowed_books' => [
                'this_month' => $this->getBorrowedCopiesBetween(
                    $thisMonthStart,
                    $thisMonthEnd
                ),

                'last_month' => $this->getBorrowedCopiesBetween(
                    $lastMonthStart,
                    $lastMonthEnd
                ),
            ],


            'top_borrowed_books_this_month' => $this->getTopBorrowedBooks(
                $thisMonthStart,
                $thisMonthEnd
            ),

            'top_borrowers_this_month' => $this->getTopBorrowers(
                $thisMonthStart,
                $thisMonthEnd
            ),
        ];
    }

    private function getBorrowedCopiesBetween(
        Carbon $from,
        Carbon $to
    ): int {
        return (int) DB::table('order_items')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->whereIn('orders.status', [
                OrderStatus::Sent->value,
                OrderStatus::Received->value,
                OrderStatus::Returned->value,
            ])
            ->whereBetween('orders.approved_at', [$from, $to])
            ->sum('order_items.quantity');
    }

    private function getCurrentlyBorrowedCopies(): int
    {
        return (int) DB::table('order_items')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->whereIn('orders.status', [
                OrderStatus::Sent->value,
                OrderStatus::Received->value,
            ])
            ->sum('order_items.quantity');
    }

    private function getTopBorrowedBooks(
        Carbon $from,
        Carbon $to
    ) {
        return DB::table('books')
            ->join('order_items', 'books.id', '=', 'order_items.book_id')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->whereIn('orders.status', [
                OrderStatus::Sent->value,
                OrderStatus::Received->value,
                OrderStatus::Returned->value,
            ])
            ->whereBetween('orders.approved_at', [$from, $to])
            ->select(
                'books.id',
                'books.title_en',
                'books.title_ar',
                DB::raw('SUM(order_items.quantity) as total_borrowed')
            )
            ->groupBy(
                'books.id',
                'books.title_en',
                'books.title_ar'
            )
            ->orderByDesc('total_borrowed')
            ->limit(3)
            ->get();
    }

    private function getTopBorrowers(
        Carbon $from,
        Carbon $to
    ) {
        return DB::table('users')
            ->join('orders', 'users.id', '=', 'orders.user_id')
            ->join('order_items', 'orders.id', '=', 'order_items.order_id')
            ->whereIn('orders.status', [
                OrderStatus::Sent->value,
                OrderStatus::Received->value,
                OrderStatus::Returned->value,
            ])
            ->whereBetween('orders.approved_at', [$from, $to])
            ->select(
                'users.id',
                'users.name',
                DB::raw('SUM(order_items.quantity) as total_borrowed')
            )
            ->groupBy('users.id', 'users.name')
            ->orderByDesc('total_borrowed')
            ->limit(2)
            ->get();
    }
    private function getTotalUsers(): int
    {
        return User::where('role', UserRole::User)->count();
    }

    private function getTotalBooks(): int
    {
        return Book::count();
    }
}
