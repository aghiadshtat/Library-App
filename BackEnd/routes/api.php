<?php
use App\Http\Controllers\AuthController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\UserController;
use App\Http\Middleware\EnsureUserIsAdmin;
use App\Http\Middleware\EnsureUserIsBorrower;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\DeviceTokenController;
use App\Http\Controllers\NotificationController;


use App\Http\Controllers\CategoryController;

Route::post('/register', [AuthController::class, 'register'])->name('register');
Route::post('/login', [AuthController::class, 'login'])->name('login');
Route::post('/admin', [AuthController::class, 'loginAdmin'])->name('admin');

Route::middleware('auth:sanctum')->group(function () {

    Route::post('/logout', [AuthController::class, 'logout'])->name('logout');
    Route::get('/me', [AuthController::class, 'me'])->name('me');

});

Route::get('/books', [BookController::class, 'index']);
Route::get('/books/{book}', [BookController::class, 'show']);

Route::middleware('auth:sanctum')->prefix('notifications')->group(function () {
    Route::get('/', [NotificationController::class, 'index']);
    Route::get('/unread-count', [NotificationController::class, 'unreadCount']);
    Route::patch('/{id}/read', [NotificationController::class, 'markAsRead']);
    Route::patch('/read-all', [NotificationController::class, 'markAllAsRead']);
});

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/device-tokens', [
        DeviceTokenController::class,
        'store',
    ]);
});

Route::get('/categories', [CategoryController::class, 'getCategoriesWithBooks']);
Route::get('/categories/search', [CategoryController::class, 'searchCategories']);
Route::get('/categories/{category}/books', [CategoryController::class, 'getBooksByCategory']);
Route::middleware('auth:sanctum')->group(function () {
    //Admin
    Route::middleware(EnsureUserIsAdmin::class)->prefix('admin')->group(function () {
        Route::post('/books', [BookController::class, 'store']);
        Route::put('/books/{book}', [BookController::class, 'update']);
        Route::delete('/books/{book}', [BookController::class, 'destroy']);

        // Admin: Get all borrowing orders
        Route::get('/orders', [OrderController::class, 'index']);
        Route::patch('/orders/{order}/send', [OrderController::class, 'send']);
        Route::patch('/orders/{order}/receive',[OrderController::class, 'receive']);
        Route::patch('/orders/{order}/return',[OrderController::class, 'returnOrder']);

        Route::get('/users', [UserController::class, 'index']);
        Route::get('/users/{user}', [UserController::class, 'show']);
        Route::patch('/users/{user}/wallet', [UserController::class, 'addFunds']);

        Route::get('/dashboard', [DashboardController::class, 'index']);
    });

    //User
    Route::middleware(EnsureUserIsBorrower::class)->group(function () {
        Route::get('/my-orders', [OrderController::class,'getMyOrders']);
        Route::post('/orders', [OrderController::class, 'store']);
    });
});

Route::middleware('auth:sanctum')->group(function () {

    // Shared: Admin and User
    Route::patch('/orders/{order}/cancel', [OrderController::class, 'cancel'])
        ->can('cancel', 'order');

    Route::get('/users/{user}/orders', [OrderController::class, 'getUserOrders'])
        ->can('viewUserOrders', 'user');

    Route::get('/orders/{order}', [OrderController::class, 'show'])
        ->can('view', 'order');

});



