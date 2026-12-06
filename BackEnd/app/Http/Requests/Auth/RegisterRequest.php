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
            'name.required' => 'الاسم مطلوب.',

            'username.regex' => 'اسم المستخدم يجب أن يحتوي فقط على أحرف إنجليزية وأرقام وشرطة سفلية (_).',
            'username.required' => 'اسم المستخدم مطلوب.',
            'username.unique' => 'اسم المستخدم مسبقاً.',

            'phone.required' => 'رقم الهاتف مطلوب.',
            'phone.digits' => 'رقم الهاتف يجب أن يتكون من 10 أرقام.',
            'phone.unique' => 'رقم الهاتف مستخدم مسبقاً.',

            'password.required' => 'كلمة المرور مطلوبة.',
            'password.min' => 'كلمة المرور يجب أن تتكون من 8 أحرف على الأقل.',
            'password.confirmed' => 'تأكيد كلمة المرور غير متطابق.',
        ];
    }
}
