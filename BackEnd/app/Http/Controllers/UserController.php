<?php

namespace App\Http\Controllers;

use App\Enums\UserRole;
use App\Models\User;
use App\Services\WalletService;
use App\Http\Requests\AddFundsRequest;
use App\Http\Resources\UserResource;
use Illuminate\Http\Request;

class UserController extends Controller
{
    public function __construct(
        private WalletService $walletService,
    ) {}

    public function index(Request $request)
    {
        $users = User::query()
            ->where('role', UserRole::User)
            ->when($request->filled('search'), function ($query) use ($request) {
                $query->where('name', 'LIKE', '%' . $request->search . '%');
            })
            ->with('wallet')
            ->latest()
            ->paginate(10);

        return UserResource::collection($users);
    }

    public function show(User $user)
    {
        $user->load('wallet');

        return new UserResource($user);
    }

    public function addFunds(AddFundsRequest $request, User $user)
    {
        $wallet = $this->walletService->addFunds(
            $user,
            $request->validated('amount')
        );

        return response()->json([
            'message' => 'Wallet funded successfully.',
            'wallet' => $wallet,
        ]);
    }
}
