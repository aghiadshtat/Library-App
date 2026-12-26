<?php
use App\Http\Controllers\AuthController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\UserController;
use App\Http\Middleware\EnsureUserIsAdmin;
use App\Http\Middleware\EnsureUserIsBorrower;
use App\Http\Middleware\EnsurePhoneIsVerified;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\DeviceTokenController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\FavoriteController;
use App\Http\Controllers\OtpController;
use App\Http\Controllers\CategoryController;

Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:5,1')->name('register');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:5,1')->name('login');
Route::post('/admin', [AuthController::class, 'loginAdmin'])->middleware('throttle:5,1')->name('admin');

Route::post('/forgot-password', [AuthController::class, 'forgotPassword'])->middleware('throttle:5,1')->name('password.forgot');
Route::post('/forgot-password/resend-otp', [AuthController::class, 'resendPasswordResetOtp'])->middleware('throttle:5,1')->name('password.resend-otp');
Route::post('/reset-password', [AuthController::class, 'resetPassword'])->middleware('throttle:5,1')->name('password.reset');

Route::middleware('auth:sanctum')->group(function () {
    Route::middleware(EnsureUserIsBorrower::class)->group(function () {
        Route::post('/otp/verify', [OtpController::class, 'verify'])->name('otp.verify');
        Route::post('/phone/resend-otp', [OtpController::class, 'resend'])->name('phone.resend-otp');
    });
    Route::post('/logout', [AuthController::class, 'logout'])->name('logout');

    Route::middleware(EnsurePhoneIsVerified::class)->group(function () {
        Route::get('/books', [BookController::class, 'index']);
        Route::get('/books/{book}', [BookController::class, 'show']);
        Route::get('/categories', [CategoryController::class, 'index']);
        Route::get('/categories/books', [CategoryController::class, 'getCategoriesWithBooks']);
        Route::get('/categories/{category}/books', [CategoryController::class, 'getBooksByCategory']);

        Route::get('/me', [AuthController::class, 'me'])->name('me');

        Route::post('/device-tokens', [DeviceTokenController::class,'store']);

        Route::prefix('notifications')->group(function () {
            Route::get('/', [NotificationController::class, 'index']);
            Route::get('/unread-count', [NotificationController::class, 'unreadCount']);
            Route::patch('/{id}/read', [NotificationController::class, 'markAsRead']);
            Route::patch('/read-all', [NotificationController::class, 'markAllAsRead']);
        });


        Route::patch('/orders/{order}/cancel', [OrderController::class, 'cancel'])->can('cancel', 'order');

        Route::get('/users/{user}/orders', [OrderController::class, 'getUserOrders'])->can('viewUserOrders', 'user');
        Route::get('/orders/{order}', [OrderController::class, 'show'])->can('view', 'order');

        //Admin
        Route::middleware(EnsureUserIsAdmin::class)->prefix('admin')->group(function () {
            Route::post('/books', [BookController::class, 'store']);
            Route::put('/books/{book}', [BookController::class, 'update']);
            Route::delete('/books/{book}', [BookController::class, 'destroy']);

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
            Route::patch('/change-password', [AuthController::class, 'changePassword']);
            // Favorites
            Route::get('/favorites', [FavoriteController::class, 'index']);
            Route::post('/books/{book}/favorite', [FavoriteController::class, 'store']);
            Route::delete('/books/{book}/favorite', [FavoriteController::class, 'destroy']);
        });
    });


});


