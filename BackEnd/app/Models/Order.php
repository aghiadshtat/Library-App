<?php

namespace App\Models;

use App\Enums\OrderStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Order extends Model
{
    protected $fillable = [
        'user_id',
        'total_price',
        'paid_amount',
        'due_date',
        'delivery_address',
        'borrow_days',
        'approved_at',
        'returned_at',
        'reminder_sent_at',
        'status',
    ];
    protected function casts(): array
    {
        return [
            'status' => OrderStatus::class,
            'reminder_sent_at' => 'datetime',
            'due_date' => 'datetime',
            'approved_at' => 'datetime',
            'returned_at' => 'datetime',
        ];
    }

    public function user():BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function orderItems():HasMany
    {
        return $this->hasMany(OrderItem::class);
    }
}
