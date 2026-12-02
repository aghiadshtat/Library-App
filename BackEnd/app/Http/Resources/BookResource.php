<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class BookResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'author' => $this->author,
            'description' => $this->description,
            'borrow_price' => $this->borrow_price,
            'total_copies' => $this->total_copies,

            'image_url' => $this->image
                ? Storage::disk('public')->url($this->image)
                : null,
            'available_copies' => $this->available_copies,

            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
