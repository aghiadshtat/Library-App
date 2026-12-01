<?php
use App\Http\Controllers\AuthController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\BorrowingOrderController;
use App\Http\Middleware\EnsureUserIsAdmin;
use App\Http\Middleware\EnsureUserIsBorrower;
use App\Models\BorrowingOrders;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register'])->name('register');

Route::post('/login', [AuthController::class, 'login'])->name('login');

Route::middleware('auth:sanctum')->group(function () {

    Route::post('/logout', [AuthController::class, 'logout'])->name('logout');

    Route::get('/me', [AuthController::class, 'me'])->name('me');

});
Route::get('/books', [BookController::class, 'index']);
Route::get('/books/{book}', [BookController::class, 'show']);

Route::middleware([
    'auth:sanctum',
    EnsureUserIsAdmin::class,
])->group(function () {
    Route::post('/books', [BookController::class, 'store']);
});


Route::middleware('auth:sanctum')->group(function () {

    // Admin: Get all borrowing orders
    Route::middleware(EnsureUserIsAdmin::class)->group(function () {
        Route::get('/borrowing-orders', [BorrowingOrderController::class, 'index']);
    });

    Route::middleware(EnsureUserIsBorrower::class)->group(function () {
        // User: Create a borrowing order
        Route::get('/my-borrowing-orders', [BorrowingOrderController::class,'getMyOrders']);
        Route::post('/borrowing-orders', [BorrowingOrderController::class, 'store']);
    });


    // User and Admin: Get borrowing orders of a specific user
    Route::get('/users/{user}/borrowing-orders', [BorrowingOrderController::class, 'getUserOrders'])->can('viewUserOrders','user');


    // User and Admin: Get one borrowing order
    Route::get('/borrowing-orders/{borrowingOrder}', [BorrowingOrderController::class, 'show'])->can('view','borrowingOrder');

});
