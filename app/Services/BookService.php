<?php

namespace App\Services;

use App\Models\Book;

class BookService
{
    public function getBooks()
    {
        return Book::paginate(10);
    }
    public function getBookById(int $id): Book
    {
        return Book::findOrFail($id);
    }
    public function createBook(array $data): Book
    {
        $data['available_copies'] = $data['total_copies'];

        return Book::create($data);
    }

}
