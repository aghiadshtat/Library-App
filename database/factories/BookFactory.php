<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<\App\Models\Book>
 */
class BookFactory extends Factory
{
    public function definition(): array
    {
        $totalCopies = fake()->numberBetween(1, 20);

        return [
            'title' => fake()->sentence(3),
            'author' => fake()->name(),
            'description' => fake()->paragraph(),

            'image' => null,

            'total_copies' => $totalCopies,
            'available_copies' => fake()->numberBetween(0, $totalCopies),
        ];
    }
}
