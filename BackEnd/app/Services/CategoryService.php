<?php

namespace App\Services;

use App\Models\Category;



class CategoryService
{
    public function getCategories(?string $category = null,?string $bookname = null) {
        $category = trim($category ?? '');
        $bookname = trim($bookname ?? '');

        $query = Category::query();

        // Search categories only if category is provided.
        if ($category !== '') {
            $query->where(function ($query) use ($category) {
                $query->whereRaw(
                    'LOWER(name_en) LIKE ?',
                    ['%' . mb_strtolower($category) . '%']
                )->orWhere('name_ar', 'LIKE', "%{$category}%");
            });
        }

        // Search books only if both category and bookname are provided.
        if ($category !== '' && $bookname !== '') {
            $query->with(['books' => function ($bookQuery) use ($bookname) {
                $bookQuery->where(function ($query) use ($bookname) {
                    $query->whereRaw(
                        'LOWER(title_en) LIKE ?',
                        ['%' . mb_strtolower($bookname) . '%']
                    )->orWhere('title_ar', 'LIKE', "%{$bookname}%");
                })->orderBy('books.id');
            }]);
        } else {
            $query->with(['books' => function ($bookQuery) {
                $bookQuery->orderBy('books.id');
            }]);
        }

        return $query->orderBy('id')->get();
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
