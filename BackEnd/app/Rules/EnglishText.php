<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

class EnglishText implements ValidationRule
{
    public function validate(
        string $attribute,
        mixed $value,
        Closure $fail
    ): void {
        if (!is_string($value)) {
            $fail("The {$attribute} must be valid English text.");
            return;
        }

        $pattern = '/^(?=.*[a-zA-Z])[a-zA-Z0-9\s.,!?;:\'"()\-]+$/u';

        if (!preg_match($pattern, $value)) {
            $fail("The {$attribute} must contain English letters only, numbers, spaces and punctuation.");
        }
    }
}
