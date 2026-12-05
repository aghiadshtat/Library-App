<?php

namespace App\Services;

use App\Models\Book;
use Illuminate\Support\Facades\Storage ;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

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
        if (isset($data['image'])) {
            $data['image'] = $data['image']->store('books', 'public');
        }
        return Book::create($data);
    }
    public function editBook(Book $book, array $data): Book
    {
        if ($book->available_copies > $data['total_copies']) {
            throw new ConflictHttpException('Available copies cannot be greater than total copies.');
        }
        if (isset($data['total_copies'])) {
            $difference = $data['total_copies'] - $book->total_copies;
            $data['available_copies'] += $difference;
        }
        //checking that the title is unique if it is being changed
        if ($book->title !== $data['title'] && Book::where('title', $data['title'])->exists()) {
            throw new ConflictHttpException('The title has already been taken.');
        }
        if (isset($data['image'])) {
            $data['image'] = $data['image']->store('books', 'public');
        }
        $book->update($data);
        return $book;
    }

    public function deleteBook(Book $book): Book
    {
        //no deletion
        if ($book->available_copies < $book->total_copies) {
            throw new ConflictHttpException('Cannot delete a book that is currently borrowed.');
        }
        if ($book->image) {
            Storage::disk('public')->delete($book->image);
        }
        $book->delete();
        return $book;
    }

    public function addCopies(Book $book, int $additionalCopies){
        if ($additionalCopies<=0){
            throw new ConflictHttpException('the additional copies should be a positive integer.');
        }
        $book->total_copies += $additionalCopies;
        $book->available_copies += $additionalCopies;
        $book->save();
        return $book;
    }
    public function reduceCopies(Book $book, int $reducedCopies){
        if ($reducedCopies<=0){
            throw new ConflictHttpException('the reduced copies should be a positive integer.');
        }
        if ($book->available_copies < $reducedCopies) {
            throw new ConflictHttpException('Cannot reduce copies below the number of currently borrowed copies.');
        }

        $book->total_copies -= $reducedCopies;
        $book->available_copies -= $reducedCopies;
        $book->save();
        return $book;
    }
}
