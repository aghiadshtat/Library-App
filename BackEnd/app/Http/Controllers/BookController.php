<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreBookRequest;
use App\Http\Resources\BookCollectionResource;
use App\Http\Resources\BookResource;
use App\Models\Book;
use App\Services\BookService;
use Illuminate\Http\JsonResponse;

class BookController extends Controller
{
    public function __construct(
        private BookService $bookService
    ) {}

    public function index()
    {
        $books = $this->bookService->getBooks();

        return  BookCollectionResource::collection($books);
    }

    public function show(Book $book): JsonResponse
    {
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
}
