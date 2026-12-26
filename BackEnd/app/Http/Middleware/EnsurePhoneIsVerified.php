<?php

namespace App\Http\Middleware;

use App\Enums\UserRole;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsurePhoneIsVerified
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user->role === UserRole::Admin) {
            return $next($request);
        }

        if (!$user->phone_verified_at) {
            return response()->json([
                'message' => 'Please verify your phone number first.',
            ], 403);
        }

        return $next($request);
    }
}
