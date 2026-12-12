<?php

namespace Database\Seeders;

use App\Models\Book;
use App\Models\Category;
use Illuminate\Database\Seeder;
use RuntimeException;

class BookSeeder extends Seeder
{
    public function run(): void
    {
        $books = [
            [
                'title_en' => 'Clean Code',
                'title_ar' => 'الشفرة النظيفة',
                'author' => 'Robert C. Martin',
                'description_en' => 'A practical guide to writing clean and maintainable code.',
                'description_ar' => 'دليل عملي لكتابة شيفرات برمجية نظيفة وسهلة الصيانة.',
                'total_copies' => 10,
                'available_copies' => 10,
                'rent_price' => 15.00,
                'categories' => ['Programming', 'Software Engineering'],
            ],
            [
                'title_en' => 'The Pragmatic Programmer',
                'title_ar' => 'المبرمج العملي',
                'author' => 'David Thomas',
                'description_en' => 'A guide to becoming a better and more effective programmer.',
                'description_ar' => 'كتاب يساعد المبرمج على تطوير مهاراته وتحسين طريقة عمله.',
                'total_copies' => 8,
                'available_copies' => 8,
                'rent_price' => 18.00,
                'categories' => ['Programming', 'Software Engineering'],
            ],
            [
                'title_en' => 'Introduction to Algorithms',
                'title_ar' => 'مقدمة في الخوارزميات',
                'author' => 'Thomas H. Cormen',
                'description_en' => 'A comprehensive introduction to computer algorithms.',
                'description_ar' => 'مرجع شامل يشرح الخوارزميات وتحليل كفاءتها.',
                'total_copies' => 6,
                'available_copies' => 6,
                'rent_price' => 25.00,
                'categories' => ['Algorithms', 'Computer Science'],
            ],
            [
                'title_en' => 'Database System Concepts',
                'title_ar' => 'مفاهيم أنظمة قواعد البيانات',
                'author' => 'Abraham Silberschatz',
                'description_en' => 'An introduction to database systems and their architecture.',
                'description_ar' => 'كتاب يشرح أنظمة قواعد البيانات وتصميمها وإدارتها.',
                'total_copies' => 7,
                'available_copies' => 7,
                'rent_price' => 20.00,
                'categories' => ['Databases', 'Computer Science'],
            ],
            [
                'title_en' => 'Computer Networks',
                'title_ar' => 'شبكات الحاسوب',
                'author' => 'Andrew S. Tanenbaum',
                'description_en' => 'A detailed introduction to computer networking.',
                'description_ar' => 'شرح شامل لمفاهيم شبكات الحاسوب وبروتوكولاتها.',
                'total_copies' => 5,
                'available_copies' => 5,
                'rent_price' => 22.00,
                'categories' => ['Networking', 'Computer Science'],
            ],
            [
                'title_en' => 'Operating System Concepts',
                'title_ar' => 'مفاهيم أنظمة التشغيل',
                'author' => 'Abraham Silberschatz',
                'description_en' => 'Learn the fundamentals of modern operating systems.',
                'description_ar' => 'كتاب يشرح أساسيات أنظمة التشغيل وإدارة العمليات والذاكرة.',
                'total_copies' => 8,
                'available_copies' => 8,
                'rent_price' => 19.00,
                'categories' => ['Operating Systems', 'Computer Science'],
            ],
            [
                'title_en' => 'Artificial Intelligence',
                'title_ar' => 'الذكاء الاصطناعي',
                'author' => 'Stuart Russell',
                'description_en' => 'An introduction to artificial intelligence principles.',
                'description_ar' => 'مقدمة في مبادئ الذكاء الاصطناعي وتطبيقاته.',
                'total_copies' => 6,
                'available_copies' => 6,
                'rent_price' => 30.00,
                'categories' => ['Artificial Intelligence', 'Computer Science'],
            ],
            [
                'title_en' => 'Python Crash Course',
                'title_ar' => 'دورة بايثون المكثفة',
                'author' => 'Eric Matthes',
                'description_en' => 'A hands-on introduction to Python programming.',
                'description_ar' => 'كتاب تطبيقي لتعلم برمجة بايثون من البداية.',
                'total_copies' => 10,
                'available_copies' => 10,
                'rent_price' => 17.00,
                'categories' => ['Programming'],
            ],
            [
                'title_en' => 'JavaScript: The Good Parts',
                'title_ar' => 'أفضل أجزاء جافاسكريبت',
                'author' => 'Douglas Crockford',
                'description_en' => 'Explore the most useful features of JavaScript.',
                'description_ar' => 'كتاب يشرح أهم ميزات لغة جافاسكريبت.',
                'total_copies' => 5,
                'available_copies' => 5,
                'rent_price' => 14.00,
                'categories' => ['Programming', 'Web Development'],
            ],
            [
                'title_en' => 'Learning React',
                'title_ar' => 'تعلم رياكت',
                'author' => 'Alex Banks',
                'description_en' => 'Build modern user interfaces with React.',
                'description_ar' => 'تعلم بناء واجهات المستخدم الحديثة باستخدام رياكت.',
                'total_copies' => 9,
                'available_copies' => 9,
                'rent_price' => 16.00,
                'categories' => ['Programming', 'Web Development'],
            ],
            [
                'title_en' => 'Laravel Up and Running',
                'title_ar' => 'الانطلاق مع لارافيل',
                'author' => 'Matt Stauffer',
                'description_en' => 'A practical guide to building applications with Laravel.',
                'description_ar' => 'دليل عملي لتطوير تطبيقات الويب باستخدام لارافيل.',
                'total_copies' => 7,
                'available_copies' => 7,
                'rent_price' => 21.00,
                'categories' => ['Programming', 'Web Development'],
            ],
            [
                'title_en' => 'Flutter in Action',
                'title_ar' => 'فلاتر بالتطبيق العملي',
                'author' => 'Eric Windmill',
                'description_en' => 'Learn to build cross-platform applications with Flutter.',
                'description_ar' => 'تعلم بناء تطبيقات متعددة المنصات باستخدام فلاتر.',
                'total_copies' => 8,
                'available_copies' => 8,
                'rent_price' => 18.00,
                'categories' => ['App Development', 'Programming'],
            ],
            [
                'title_en' => 'Design Patterns',
                'title_ar' => 'أنماط التصميم البرمجي',
                'author' => 'Erich Gamma',
                'description_en' => 'Understand reusable object-oriented software design patterns.',
                'description_ar' => 'شرح أنماط التصميم القابلة لإعادة الاستخدام في البرمجة الكائنية.',
                'total_copies' => 5,
                'available_copies' => 5,
                'rent_price' => 24.00,
                'categories' => ['Programming', 'Software Engineering'],
            ],
            [
                'title_en' => 'The Art of Computer Programming',
                'title_ar' => 'فن البرمجة الحاسوبية',
                'author' => 'Donald Knuth',
                'description_en' => 'A classic reference on computer programming and algorithms.',
                'description_ar' => 'مرجع كلاسيكي في البرمجة والخوارزميات.',
                'total_copies' => 4,
                'available_copies' => 4,
                'rent_price' => 35.00,
                'categories' => ['Programming', 'Computer Science'],
            ],
            [
                'title_en' => 'Head First SQL',
                'title_ar' => 'تعلم SQL بطريقة مبسطة',
                'author' => 'Lynn Beighley',
                'description_en' => 'Learn SQL through practical examples and exercises.',
                'description_ar' => 'تعلم لغة SQL من خلال أمثلة وتمارين عملية.',
                'total_copies' => 9,
                'available_copies' => 9,
                'rent_price' => 13.00,
                'categories' => ['Databases', 'Programming'],
            ],
            [
                'title_en' => 'Deep Learning',
                'title_ar' => 'التعلم العميق',
                'author' => 'Ian Goodfellow',
                'description_en' => 'An introduction to deep learning and neural networks.',
                'description_ar' => 'مقدمة في التعلم العميق والشبكات العصبية.',
                'total_copies' => 6,
                'available_copies' => 6,
                'rent_price' => 28.00,
                'categories' => ['Deep Learning', 'Machine Learning'],
            ],
            [
                'title_en' => 'Data Science from Scratch',
                'title_ar' => 'علم البيانات من الصفر',
                'author' => 'Joel Grus',
                'description_en' => 'Learn the foundations of data science using Python.',
                'description_ar' => 'تعلم أساسيات علم البيانات باستخدام بايثون.',
                'total_copies' => 8,
                'available_copies' => 8,
                'rent_price' => 20.00,
                'categories' => ['Statistics', 'Machine Learning'],
            ],
            [
                'title_en' => 'The Linux Command Line',
                'title_ar' => 'سطر أوامر لينكس',
                'author' => 'William Shotts',
                'description_en' => 'Learn how to work efficiently with the Linux terminal.',
                'description_ar' => 'تعلم التعامل مع الطرفية وأوامر نظام لينكس.',
                'total_copies' => 7,
                'available_copies' => 7,
                'rent_price' => 15.00,
                'categories' => ['Operating Systems', 'Computer Science'],
            ],
            [
                'title_en' => 'Software Engineering',
                'title_ar' => 'هندسة البرمجيات',
                'author' => 'Ian Sommerville',
                'description_en' => 'An introduction to software engineering principles and practices.',
                'description_ar' => 'شرح مبادئ وممارسات هندسة البرمجيات.',
                'total_copies' => 10,
                'available_copies' => 10,
                'rent_price' => 23.00,
                'categories' => ['Software Engineering', 'Computer Science'],
            ],
            [
                'title_en' => 'Computer Organization and Design',
                'title_ar' => 'تنظيم وتصميم الحاسوب',
                'author' => 'David Patterson',
                'description_en' => 'Understand computer architecture and processor design.',
                'description_ar' => 'تعرف على بنية الحاسوب وتصميم المعالجات.',
                'total_copies' => 6,
                'available_copies' => 6,
                'rent_price' => 22.00,
                'categories' => ['Computer Science'],
            ],
        ];

        foreach ($books as $bookData) {
            $categoryNames = $bookData['categories'];
            unset($bookData['categories']);

            $categories = Category::query()
                ->whereIn('name_en', $categoryNames)
                ->pluck('id');

            if ($categories->count() !== count($categoryNames)) {
                throw new RuntimeException(
                    'A book references a category that has not been seeded.'
                );
            }

            $book = Book::updateOrCreate(
                ['title_en' => $bookData['title_en']],
                $bookData
            );
            $book->categories()->sync($categories);
        }
    }
}
