<?php

use App\Models\Book;
use App\Models\Category;
use App\Services\CategoryService;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

test('category search matches category names', function () {
    $category = Category::create([
        'name_en' => 'Programming',
        'name_ar' => 'برمجة',
    ]);

    $book = Book::create([
        'title_en' => 'Laravel Basics',
        'title_ar' => 'أساسيات لارافيل',
        'author' => 'Test Author',
        'description_en' => 'English description',
        'description_ar' => 'الوصف العربي',
        'rent_price' => 10,
        'total_copies' => 2,
        'available_copies' => 2,
    ]);

    $category->books()->attach($book);

    $results = app(CategoryService::class)->getCategories('ProGram');

    expect($results)->toHaveCount(1)
        ->and($results->first()->id)->toBe($category->id)
        ->and($results->first()->books)->toHaveCount(1);
});

test('category search matches english and arabic book titles', function () {
    $category = Category::create([
        'name_en' => 'General',
        'name_ar' => 'عام',
    ]);

    $matchingBook = Book::create([
        'title_en' => 'Clean Architecture',
        'title_ar' => 'معمارية نظيفة',
        'author' => 'Robert Martin',
        'description_en' => 'English description',
        'description_ar' => 'الوصف العربي',
        'rent_price' => 15,
        'total_copies' => 3,
        'available_copies' => 3,
    ]);

    $otherBook = Book::create([
        'title_en' => 'Database Guide',
        'title_ar' => 'دليل قواعد البيانات',
        'author' => 'Test Author',
        'description_en' => 'English description',
        'description_ar' => 'الوصف العربي',
        'rent_price' => 12,
        'total_copies' => 1,
        'available_copies' => 1,
    ]);

    $category->books()->attach([$matchingBook->id, $otherBook->id]);

    $englishResults = app(CategoryService::class)->getCategories('architecture');
    $arabicResults = app(CategoryService::class)->getCategories('معمارية');

    expect($englishResults)->toHaveCount(1)
        ->and($englishResults->first()->books)->toHaveCount(1)
        ->and($englishResults->first()->books->first()->id)->toBe($matchingBook->id)
        ->and($arabicResults)->toHaveCount(1)
        ->and($arabicResults->first()->books)->toHaveCount(1)
        ->and($arabicResults->first()->books->first()->id)->toBe($matchingBook->id);
});
