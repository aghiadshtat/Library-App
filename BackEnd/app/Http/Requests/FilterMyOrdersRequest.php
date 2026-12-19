<?php

namespace App\Http\Requests;

use App\Enums\OrderStatus;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class FilterMyOrdersRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'from' => [
                'sometimes',
                'nullable',
                'date_format:Y-m-d',
            ],

            'to' => [
                'sometimes',
                'nullable',
                'date_format:Y-m-d',
                ...($this->filled('from')
                    ? ['after_or_equal:from']
                    : []),
            ],
            'status' => [
                'sometimes',
                'nullable',
                Rule::enum(OrderStatus::class),
            ],
        ];
    }
}
