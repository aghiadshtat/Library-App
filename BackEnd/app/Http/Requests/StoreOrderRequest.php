<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            // Order items
            'items' => [
                'required',
                'array',
                'min:1',
            ],

            'items.*' => [
                'required',
                'array:book_id,quantity',
            ],

            'items.*.book_id' => [
                'required',
                'integer',
                'exists:books,id',
                'distinct',
            ],


            'items.*.quantity' => [
                'required',
                'integer',
                'min:1',
            ],

            // Borrow duration
            'borrow_days' => [
                'required',
                'integer',
                'min:1',
                'max:30',
            ],

            // Delivery address
            'address_type' => [
                'required',
                Rule::in(['saved', 'custom']),
            ],

            'delivery_address' => [
                'required_if:address_type,custom',
                'nullable',
                'string',
                'max:255',
            ],

            'save_address' => [
                'required_if:address_type,custom',
                'boolean',
            ],
        ];
    }
}
