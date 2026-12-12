<?php

namespace App\Http\Controllers;

use App\Http\Resources\CategoryResource;
use App\Http\Resources\BookCollectionResource;
use App\Http\Resources\CategoryWithBooksResource;
use App\Models\Category;
use App\Services\CategoryService;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    public function __construct(
        private CategoryService $categoryService
    ) {}

    public function index(Request $request)
    {
        $search = $request->query('search');

        $categories = $this->categoryService->getCategories($search);

        if ($search !== null && trim($search) !== '') {
            return CategoryWithBooksResource::collection($categories);
        }

        return CategoryResource::collection($categories);
    }

    public function getCategoriesWithBooks(Request $request)
    {
        $categories = $this->categoryService
            ->getCategoriesWithBooks();

        return response()->json([
            'categories' => CategoryWithBooksResource::collection($categories)
                ->resolve($request),
        ]);
    }

    public function getBooksByCategory(
        Request $request,
        Category $category
    ) {
        $validated = $request->validate([
            'per_page' => [
                'sometimes',
                'integer',
                'min:1',
                'max:50',
            ],
        ]);

        $perPage = $validated['per_page'] ?? 10;

        $books = $this->categoryService
            ->getBooksByCategory($category, $perPage);

        return BookCollectionResource::collection($books);
    }
}
