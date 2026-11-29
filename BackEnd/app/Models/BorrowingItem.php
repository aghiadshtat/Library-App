<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BorrowingItem extends Model
{
    protected $fillable = [
        'quantity',
        'borrow_price',
    ];
    public function borrowingOrder():BelongsTo
    {
        return $this->belongsTo(BorrowingOrder::class);
    }

    public function book():BelongsTo
    {
        return $this->belongsTo(Book::class);
    }
}
