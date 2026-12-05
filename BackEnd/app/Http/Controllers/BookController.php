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

    public function update(Book $book, StoreBookRequest $request): JsonResponse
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

    public function addTotalCopies(Book $book, int $additionalCopies): JsonResponse
    {
        $book = $this->bookService->addCopies(
            $book,
            $additionalCopies
        );

        return response()->json([
            'message' => 'Total copies updated successfully.',
            'book' => new BookResource($book),
        ], 200);
    }
    public function reduceTotalCopies(Book $book, int $reducedCopies): JsonResponse
    {
        $book = $this->bookService->reduceCopies(
            $book,
            $reducedCopies
        );

        return response()->json([
            'message' => 'Total copies updated successfully.',
            'book' => new BookResource($book),
        ], 200);
    }
}
