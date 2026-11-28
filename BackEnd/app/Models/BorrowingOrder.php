<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BorrowingOrder extends Model
{
    protected $fillable = [
        'user_id',
        'total_price',
        'due_date',
        'approved_at',
        'returned_at',
        'status',
    ];

    public function user():BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function borrowingItems():HasMany
    {
        return $this->hasMany(BorrowingItem::class);
    }
}
