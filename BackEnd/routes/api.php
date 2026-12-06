<?php
use App\Http\Controllers\AuthController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\OrderController;
use App\Http\Middleware\EnsureUserIsAdmin;
use App\Http\Middleware\EnsureUserIsBorrower;
use Illuminate\Support\Facades\Route;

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

Route::get('/categories', [CategoryController::class, 'index']);

Route::middleware('auth:sanctum')->group(function () {
    //Admin
    Route::middleware(EnsureUserIsAdmin::class)->prefix('admin')->group(function () {
        Route::post('/books', [BookController::class, 'store']);
        Route::put('/books/{book}', [BookController::class, 'update']);
        Route::delete('/books/{book}', [BookController::class, 'destroy']);

        // Admin: Get all borrowing orders
        Route::get('/orders', [OrderController::class, 'index']);

        // User and Admin: Get borrowing orders of a specific user
        Route::get('/users/{user}/orders', [OrderController::class, 'getUserOrders'])->can('viewUserOrders','user');

        // User and Admin: Get one borrowing order
        Route::get('/orders/{order}', [OrderController::class, 'show'])->can('view','order');

    });

    //User
    Route::middleware(EnsureUserIsBorrower::class)->group(function () {
    Route::get('/my-orders', [OrderController::class,'getMyOrders']);
        Route::post('/orders', [OrderController::class, 'store']);

        // User and Admin: Get borrowing orders of a specific user
        Route::get('/users/{user}/orders', [OrderController::class, 'getUserOrders'])->can('viewUserOrders','user');


        // User and Admin: Get one borrowing order
        Route::get('/orders/{order}', [OrderController::class, 'show'])->can('view','order');
    });




});
