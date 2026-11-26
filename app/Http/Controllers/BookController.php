<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreBookRequest;
use App\Services\BookService;
use Illuminate\Http\JsonResponse;

class BookController extends Controller
{
    public function __construct(
        private BookService $bookService
    ) {}

    public function index(): JsonResponse
    {
        $books = $this->bookService->getBooks();

        return response()->json($books);
    }

    public function store(StoreBookRequest $request): JsonResponse
    {
        $book = $this->bookService->createBook(
            $request->validated()
        );

        return response()->json([
            'message' => 'Book created successfully.',
            'book' => $book,
        ], 201);
    }
}
