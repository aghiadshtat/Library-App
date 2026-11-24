<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class LoginRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'phone' => ['required', 'string', 'digits:10'],

            'password' => ['required', 'string'],
        ];
    }
    public function messages(): array
    {
        return [
            'phone.required' => 'رقم الهاتف مطلوب.',
            'phone.digits' => 'رقم الهاتف يجب أن يتكون من 10 أرقام.',

            'password.required' => 'كلمة المرور مطلوبة.',
        ];
    }
}
