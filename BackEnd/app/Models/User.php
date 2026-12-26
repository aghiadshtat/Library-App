<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use App\Enums\UserRole;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Laravel\Sanctum\HasApiTokens;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasFactory, Notifiable,HasApiTokens;
    protected $fillable = [
        'name',
        'username',
        'phone',
        'address',
        'password',
        'role',
        "phone_verified_at",
    ];
    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected static function booted(): void
    {
        static::created(function (User $user) {
            if ($user->role !== UserRole::Admin) {
                $user->wallet()->create([
                    'balance' => 0,
                ]);
            }
        });
    }
    protected function casts(): array
    {
        return [
            'phone_verified_at' => 'datetime',
            'password' => 'hashed',
            'role' => UserRole::class
        ];
    }

    public function wallet():HasOne
    {
        return $this->hasOne(Wallet::class);
    }

    public function deviceToken(): HasOne
    {
        return $this->hasOne(DeviceToken::class);
    }

    public function orders():HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class);
    }
    public function favorites(): BelongsToMany
{
    return $this->belongsToMany(Book::class, 'favorites')
        ->withTimestamps();
}
}
