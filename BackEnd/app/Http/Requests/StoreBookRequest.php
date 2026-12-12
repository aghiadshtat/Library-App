<?php

namespace App\Http\Requests;

use App\Rules\ArabicText;
use App\Rules\EnglishText;
use App\Rules\TextInLanguage;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreBookRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'title_en' => [
            'required',
            'string',
            'max:255',
            new EnglishText(),
            'unique:books,title_en',
        ],

        'title_ar' => [
            'required',
            'string',
            'max:255',
            new ArabicText(),
            'unique:books,title_ar',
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

            'author' => [
                'required',
                'string',
                'max:255',
            ],

            'image' => [
                'nullable',
                'image',
                'mimes:jpeg,png,jpg,webp',
                'max:2048',
            ],

            'total_copies' => [
                'required',
                'integer',
                'min:1',
            ],

            'rent_price' => [
                'required',
                'numeric',
                'min:0',
            ],
            'category_ids' => ['required', 'array', 'min:1','max:3'],
            'category_ids.*' => ['required', 'integer', 'distinct', 'exists:categories,id'],
        ];
    }
}
