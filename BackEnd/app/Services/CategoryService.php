<?php

namespace App\Services;

use App\Models\Category;



class CategoryService
{
public function getCategories(?string $search = null)
{
    $query = Category::query();

    if ($search !== null && trim($search) !== '') {
        $search = trim($search);

        $query->where(function ($query) use ($search) {
            $query->whereRaw(
                'LOWER(name_en) LIKE ?',
                ['%' . mb_strtolower($search) . '%']
            )->orWhere('name_ar', 'LIKE', "%{$search}%");
        });
    }

    $categories = $query->orderBy('id')->get();

    if ($search !== null && trim($search) !== '') {
        foreach ($categories as $category) {
            $category->setRelation(
                'books',
                $category->books()->orderBy('books.id')->get()
            );
        }
    }

    return $categories;
}

    public function getCategoriesWithBooks()
    {
        $categories = Category::orderBy('id')->paginate(30);

        foreach ($categories as $category) {
            $books = $category->books()
                ->orderBy('books.id')
                ->get();

            $category->setRelation('books', $books);
        }

        return $categories;
    }

    public function getBooksByCategory(Category $category)
    {
        return $category->books()
            ->orderBy('books.id')
            ->paginate(30);
    }


}
