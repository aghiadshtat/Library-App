<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreBookRequest;
use App\Http\Requests\UpdateBookRequest;
use App\Http\Resources\BookCollectionResource;
use App\Http\Resources\BookResource;
use App\Models\Book;
use App\Services\BookService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class BookController extends Controller
{
    public function __construct(
        private BookService $bookService
    ) {}

    // public function index()
    // {
    //     $books = $this->bookService->getBooks();

    //     return  BookCollectionResource::collection($books);
    // }

    public function index(Request $request)
{
    $categoryId = $request->query('category_id');

    $books = $this->bookService->getBooks(
        $categoryId ? (int) $categoryId : null
    );

    return BookCollectionResource::collection($books);
}

    // public function show(Book $book): JsonResponse
    // {
    //     return response()->json(new BookResource($book));
    // }

    public function show(Book $book): JsonResponse
{
    $book->load('categories');

    return response()->json(new BookResource($book));
}

    public function store(StoreBookRequest $request): JsonResponse
    {
        $book = $this->bookService->createBook(
            $request->validated()
        );

        return response()->json([
            'message' => 'Book created successfully.',
            'book' => new BookResource($book),
        ], 201);
    }

    public function update(Book $book, UpdateBookRequest $request): JsonResponse
    {
        $book = $this->bookService->editBook(
            $book,
            $request->validated()
        );

        return response()->json([
            'message' => 'Book edited successfully.',
            'book' => new BookResource($book),
        ], 200);
    }

    public function destroy(Book $book): JsonResponse
    {
        $book = $this->bookService->deleteBook(
            $book
        );

        return response()->json([
            'message' => 'Book deleted successfully.',
        ], 204);
    }
}
