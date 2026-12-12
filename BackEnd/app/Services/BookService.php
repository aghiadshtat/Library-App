<?php

namespace App\Services;

use App\Models\Book;
use Illuminate\Support\Facades\Storage ;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

class BookService
{
    public function getBooks(?string $search = null)
{
    $query = Book::query();
    if ($search !== null && trim($search) !== '') {
        $search = mb_strtolower(trim($search));

        $query->where(function ($q) use ($search) {
            $q->whereRaw(
                'LOWER(title_en) LIKE ?',
                ["%{$search}%"]
            )->orWhereRaw(
                'LOWER(title_ar) LIKE ?',
                ["%{$search}%"]
            );
        });

        return $query->orderBy('id')->get();
    }

    return $query->orderBy('id')->paginate(30);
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
        $data['image_url'] = $data['image']->store('books', 'public');
        unset($data['image']);
    }
    $book = Book::create($data);
    $book->categories()->attach($categoryIds);

    return $book->load('categories');
}

    public function editBook(Book $book, array $data): Book
    {
        $categoryIds = $data['category_ids'];
        unset($data['category_ids']);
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
        $book->categories()->sync($categoryIds);
        return $book->refresh()->load('categories');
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
