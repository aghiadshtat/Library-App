<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $totalPrice = (int) round((float) $this->total_price * 100);
        $paidAmount = (int) round((float) $this->paid_amount * 100);

        $remainingAmount = max(0, $totalPrice - $paidAmount);

        if ($paidAmount == 0) {
            $paymentStatus = 'unpaid';
        } elseif ($remainingAmount == 0) {
            $paymentStatus = 'paid';
        } else {
            $paymentStatus = 'partially_paid';
        }

        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'due_date' => $this->due_date,
            'borrow_days' => $this->borrow_days,
            'approved_at' => $this->approved_at,
            'returned_at' => $this->returned_at,
            'created_at' => $this->created_at,
            'delivery_address' => $this->delivery_address,
            'status' => $this->status,
            'total_price' => $this->total_price,
            'paid_amount' => $this->paid_amount,
            'remaining_amount' => number_format(
                $remainingAmount / 100,
                2,
                '.',
                ''
            ),
            'payment_status' => $paymentStatus,
            'items' => OrderItemResource::collection(
                $this->whenLoaded('orderItems')
            ),
            'user' => new UserResource($this->whenLoaded('user')),
        ];
    }
}