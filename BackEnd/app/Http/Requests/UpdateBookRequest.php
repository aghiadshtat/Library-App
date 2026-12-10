<?php

namespace App\Http\Requests;

use App\Rules\ArabicText;
use App\Rules\EnglishText;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateBookRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $book = $this->route('book');

        return [
            'title_en' => [
                'required',
                'string',
                'max:255',
                Rule::unique('books', 'title_en')->ignore($book),
                new EnglishText(),
            ],

            'title_ar' => [
                'required',
                'string',
                'max:255',
                Rule::unique('books', 'title_ar')->ignore($book),
                new ArabicText(),
            ],

            'author' => [
                'required',
                'string',
                'max:255',
            ],

            'description_en' => [
                'required',
                'string',
                new EnglishText(),
            ],

            'description_ar' => [
                'required',
                'string',
                new ArabicText(),
            ],

            'copies_change' => [
                'required',
                'integer',
            ],

            'rent_price' => [
                'required',
                'numeric',
                'min:0',
            ],

            'image' => [
                'nullable',
                'image',
                'mimes:jpeg,png,jpg,webp',
                'max:2048',
            ],
            'category_ids' => [
    'required',
    'array',
    'min:1',
    'max:3',
],

'category_ids.*' => [
    'required',
    'integer',
    'distinct',
    'exists:categories,id',
],
        ];
    }
}
