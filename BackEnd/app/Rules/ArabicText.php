<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

class ArabicText implements ValidationRule
{
    public function validate(
        string $attribute,
        mixed $value,
        Closure $fail
    ): void {
        if (!is_string($value)) {
            $fail("The {$attribute} must be valid Arabic text.");
            return;
        }

        $pattern = '/^(?=.*[\x{0621}-\x{064A}\x{066E}-\x{06D3}\x{06FA}-\x{06FC}\x{0750}-\x{077F}\x{08A0}-\x{08C9}])[\x{0621}-\x{064A}\x{066E}-\x{06D3}\x{06FA}-\x{06FC}\x{0750}-\x{077F}\x{08A0}-\x{08C9}\x{064B}-\x{065F}\x{0670}0-9\x{0660}-\x{0669}\s.,!?;:\'"()\-]+$/u';

        if (!preg_match($pattern, $value)) {
            $fail("The {$attribute} must contain Arabic letters only, numbers, spaces and punctuation.");
        }
    }
}
