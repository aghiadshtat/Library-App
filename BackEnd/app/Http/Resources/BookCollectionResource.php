<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class BookCollectionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title_ar' => $this->title_ar,
            'title_en' => $this->title_en,
            'author' => $this->author,
            'description_en' => $this->description_en,
            'rent_price' => $this->rent_price,
            'available_copies'=>$this->available_copies,
            'image_url' => $this->image_url
                ? Storage::disk('public')->url($this->image_url)
                : null,
            'categories' => CategoryResource::collection(
                $this->whenLoaded('categories')
            ),
        ];
    }
}
