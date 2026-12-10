<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

use App\Http\Resources\CategoryResource;

class BookResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title_en' => $this->title_en,
            'title_ar' => $this->title_ar,
            'author' => $this->author,
            'description_en' => $this->description_en,
            'description_ar' => $this->description_ar,
            'total_copies' => $this->total_copies,
            'rent_price' => $this->rent_price,

            'categories' => CategoryResource::collection(
    $this->whenLoaded('categories')
    ),
            'image_url' => $this->image_url
                ? Storage::disk('public')->url($this->image_url)
                : null,
            'available_copies' => $this->available_copies,

            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
