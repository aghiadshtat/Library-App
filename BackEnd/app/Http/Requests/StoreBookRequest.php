<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreBookRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'title' => ['required', 'string', 'max:255','unique:books,title'],
            'author' => ['required', 'string', 'max:255'],
            'description' => ['required', 'string'],
            'borrow_price' => ['required', 'numeric', 'min:0'],
            'image' => [
                'nullable',
                'image',
                'mimes:jpeg,png,jpg,webp',
                'max:2048',
            ],

            'total_copies' => ['required', 'integer', 'min:1'],
        ];
    }
}
