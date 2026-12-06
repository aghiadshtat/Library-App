<?php

namespace App\Services;

use App\Models\Book;
use Illuminate\Support\Facades\Storage ;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

class BookService
{
    // public function getBooks()
    // {
    //     return Book::paginate(10);
    // }
    public function getBooks(?int $categoryId = null)
{
    return Book::with('categories')
        ->when($categoryId, function ($query) use ($categoryId) {
            $query->whereHas('categories', function ($query) use ($categoryId) {
                $query->where('categories.id', $categoryId);
            });
        })
        ->paginate(10);
}

    public function getBookById(int $id): Book
    {
        return Book::findOrFail($id);
    }
    public function createBook(array $data): Book
{
    $categoryIds = $data['category_ids'];

    unset($data['category_ids']);

    $data['available_copies'] = $data['total_copies'];

    if (isset($data['image'])) {
        $data['image'] = $data['image']->store('books', 'public');
    }

    $book = Book::create($data);

    $book->categories()->attach($categoryIds);

    return $book->load('categories');
}
    public function editBook(Book $book, array $data): Book
    {
        $this->addCopies($book, $data['copies_change']);
        unset($data['copies_change']);

        if (isset($data['image'])) {
            $oldImage = $book->image_url;
            $data['image_url'] = $data['image']->store('books', 'public');
            unset($data['image']);
            if ($oldImage) {
                Storage::disk('public')->delete($oldImage);
            }
        }

        $book->update($data);
        return $book->refresh();
    }

    public function deleteBook(Book $book): Book
    {
        if ($book->available_copies < $book->total_copies) {
            throw new ConflictHttpException(
                'Cannot delete a book that is currently borrowed.'
            );
        }

        $this->addCopies($book, -$book->total_copies);

        return $book->refresh();
    }

public function addCopies(Book $book, int $Copies)
{
    if ($Copies < 0) {
        if ($book->available_copies + $Copies < 0) {
            throw new ConflictHttpException(
                'Cannot reduce copies below the number of currently borrowed copies.'
            );
        }
    }
    $book->total_copies += $Copies;
    $book->available_copies += $Copies;
    $book->save();
    return $book;
}
}
