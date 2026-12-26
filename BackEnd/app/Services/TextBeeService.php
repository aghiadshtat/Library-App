<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use RuntimeException;

class TextBeeService
{
    public function sendSms(string $phone, string $message): void
    {
        $response = Http::withHeaders([
            'x-api-key' => config('services.textbee.api_key'),
        ])
            ->timeout(15)
            ->post('https://api.textbee.dev/api/v1/gateway/send-sms', [
                'deviceId' => config('services.textbee.device_id'),
                'recipients' => [$phone],
                'message' => $message,
                'simSlotIndex' => 1,
            ]);

        if ($response->failed()) {
            throw new RuntimeException(
                'TextBee SMS request failed with status: ' . $response->body()
            );
        }
    }
}
