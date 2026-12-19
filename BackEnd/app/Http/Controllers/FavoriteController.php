<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Book;
use App\Http\Resources\BookResource;


class FavoriteController extends Controller
{
    public function index(Request $request)
{
    $books = $request->user()
        ->favorites()
        ->with('categories')
        ->get();

    return BookResource::collection($books);
}

public function store(Request $request, Book $book)
{
    $request->user()->favorites()->syncWithoutDetaching([$book->id]);

    return response()->json([
        'message' => 'Book added to favorites successfully.',
    ], 201);
}

public function destroy(Request $request, Book $book)
{
    $request->user()->favorites()->detach($book->id);

    return response()->json([
        'message' => 'Book removed from favorites successfully.',
    ]);
}
}
