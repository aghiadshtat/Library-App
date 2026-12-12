<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreDeviceTokenRequest;
use App\Services\DeviceTokenService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DeviceTokenController extends Controller
{
    public function __construct(
        private DeviceTokenService $deviceTokenService
    ) {}

    public function store(StoreDeviceTokenRequest $request): JsonResponse
    {
        $this->deviceTokenService->register(
            $request->user(),
            $request->validated()
        );

        return response()->json([
            'message' => 'Device token registered successfully.',
        ]);
    }
}
