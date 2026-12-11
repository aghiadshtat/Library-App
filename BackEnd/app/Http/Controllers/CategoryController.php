<?php

namespace App\Http\Controllers;

use App\Http\Resources\CategoryResource;
use App\Http\Resources\BookCollectionResource;
use App\Models\Category;
use Illuminate\Http\Request;
class CategoryController extends Controller
{
   public function getCategoriesWithBooks(Request $request)
{
    $validated = $request->validate([
        'books_per_category' => ['sometimes', 'integer', 'min:1', 'max:30'],
    ]);

    $limit = $validated['books_per_category'] ?? 10;

    $categories = Category::orderBy('id')->get();

    foreach ($categories as $category) {
        $books = $category->books()
            ->orderBy('books.id')
            ->limit($limit)
            ->get();

        $category->setRelation('books', $books);
    }

    return response()->json([
        'categories' => CategoryResource::collection($categories)->resolve($request),
    ]);
}
public function getBooksByCategory(Request $request, Category $category)
{
    $validated = $request->validate([
        'per_page' => ['sometimes', 'integer', 'min:1', 'max:50'],
    ]);

    $perPage = $validated['per_page'] ?? 10;

    $books = $category->books()
        ->orderBy('books.id')
        ->paginate($perPage);

    return BookCollectionResource::collection($books);
}
public function searchCategories(Request $request)
{
    $validated = $request->validate([
        'search' => ['required', 'string', 'max:255'],
        'books_per_category' => ['sometimes', 'integer', 'min:1', 'max:30'],
    ]);

    $search = trim($validated['search']);
    $limit = $validated['books_per_category'] ?? 10;

    $categories = Category::where(function ($query) use ($search) {
        $query->whereRaw(
            'LOWER(name_en) LIKE ?',
            ['%' . mb_strtolower($search) . '%']
        )->orWhere('name_ar', 'LIKE', "%{$search}%");
    })
        ->orderBy('id')
        ->get();

    foreach ($categories as $category) {
        $books = $category->books()
            ->orderBy('books.id')
            ->limit($limit)
            ->get();

        $category->setRelation('books', $books);
    }

    return response()->json([
        'categories' => CategoryResource::collection($categories)
            ->resolve($request),
    ]);
}
}
