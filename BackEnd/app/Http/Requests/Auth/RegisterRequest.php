<?php

namespace App\Http\Requests\Auth;

use App\Rules\EnglishText;
use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => [
                'required',
                'string',
                'max:255',
                new EnglishText(),
            ],

            'username' => [
                'required',
                'string',
                'min:3',
                'max:30',
                'regex:/^[a-z0-9_]+$/',
                'unique:users,username',
            ],

            'phone' => [
                'required',
                'string',
                'digits:10',
                'regex:/^09/',
                'unique:users,phone',
            ],

            'password' => [
                'required',
                'string',
                'min:8',
                'confirmed',
            ],
        ];
    }
    public function messages(): array
    {
        return [
            'name.required' => 'name is required.',

            'username.regex' => 'username must contain only English letters, numbers, and underscores (_).',
            'username.required' => 'username is required.',
            'username.unique' => 'username is already taken.',

            'phone.required' => 'phone is required.',
            'phone.digits' => 'phone must be 10 digits.',
            'phone.unique' => 'phone is already taken.',

            'password.required' => 'password is required.',
            'password.min' => 'password must be at least 8 characters.',
            'password.confirmed' => 'password confirmation does not match.',
        ];
    }
}
