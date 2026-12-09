<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class FilterAdminOrdersRequest extends FormRequest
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
        ];
    }
}
