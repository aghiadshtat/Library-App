<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Book extends Model
{
    /** @use HasFactory<\Database\Factories\BookFactory> */
    use HasFactory;
    protected $fillable = [
        'title',
        'author',
        'description',
        'borrow_price',
        'image',
        'total_copies',
        'available_copies'
    ];


    public function borrowingOrders():HasMany
    {
        return $this->hasMany(BorrowingOrder::class);
    }
}
