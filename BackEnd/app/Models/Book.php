<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Book extends Model
{

    protected $fillable = [
        'title_ar',
        'title_en',
        'author',
        'description_ar',
        'description_en',
        'rent_price',
        'image_url',
        'total_copies',
        'available_copies'
    ];


    public function orderItems():HasMany
    {
        return $this->hasMany(OrderItem::class);
    }

    #Added by Rabie
    public function categories(): BelongsToMany
    {
        return $this->belongsToMany(Category::class);
    }
    
    public function favoritedBy(): BelongsToMany
{
    return $this->belongsToMany(User::class, 'favorites')
        ->withTimestamps();
}
}
