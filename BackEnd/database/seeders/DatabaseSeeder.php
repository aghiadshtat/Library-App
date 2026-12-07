<?php

namespace Database\Seeders;
use App\Enums\UserRole;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class DatabaseSeeder extends Seeder
{

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // User::factory(10)->create();

        User::create([
            'name'=>'Aghiad Shtat',
            'username' => 'aghiadshtat',
            'phone' => '0998564347',
            'role' => UserRole::Admin,
            'phone_verified_at' => now(),
            'password' => "123456789"
        ]);
        User::create([
            'name'=>'ismail haider',
            'username' => 'ismailhaider',
            'phone' => '0999999999',
            'role' => UserRole::User,
            'phone_verified_at' => now(),
            'password' => "123456789"
        
            ]);
        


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
            ],
        ];

        foreach ($books as $book) {
            DB::table('books')->insert([
                ...$book,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }

        DB::transaction(function () {

            // Get Ismael's user account
            $user = DB::table('users')
                ->where('username', 'ismailhaider')
                ->first();

            if (!$user) {
                // throw new RuntimeException('Ismael user was not found.');
            }

            // Get available books
            $books = DB::table('books')
                ->orderBy('id')
                ->get();

            if ($books->count() < 2) {
                // throw new RuntimeException(
                //     'You need at least 2 books before running OrderSeeder.'
                // );
            }

            // Remove previous orders created by this seeder only
            DB::table('orders')
                ->where('user_id', $user->id)
                ->where('delivery_address', 'like', '[SEED]%')
                ->delete();

            // 20 orders: 4 for each status
            $statuses = [
                'preparing',
                'preparing',
                'preparing',
                'preparing',

                'sent',
                'sent',
                'sent',
                'sent',

                'received',
                'received',
                'received',
                'received',

                'returned',
                'returned',
                'returned',
                'returned',

                'canceled',
                'canceled',
                'canceled',
                'canceled',
            ];

            foreach ($statuses as $index => $status) {

                $borrowDays = [3, 7, 10, 14, 30][$index % 5];

                // Different creation dates depending on status
                $daysAgo = match ($status) {
                    'preparing' => $index % 4,
                    'sent' => 2 + ($index % 4),
                    'received' => 3 + ($index % 4),
                    'returned' => 20 + ($index % 10),
                    'canceled' => 1 + ($index % 5),
                };

                $createdAt = Carbon::now()
                    ->subDays($daysAgo)
                    ->subHours($index);

                $dueDate = $createdAt->copy()
                    ->addDays($borrowDays);

                $approvedAt = in_array($status, [
                    'sent',
                    'received',
                    'returned',
                ])
                    ? $createdAt->copy()->addHours(2)
                    : null;

                $returnedAt = $status === 'returned'
                    ? $dueDate->copy()->subDays(1)
                    : null;

                // Select two books for each order
                $firstBook = $books[$index % $books->count()];

                $secondBook = $books[
                    ($index + 1) % $books->count()
                ];

                $firstPrice = (float) $firstBook->rent_price;
                $secondPrice = (float) $secondBook->rent_price;

                $totalPrice = $firstPrice + $secondPrice;

                // Create order
                $orderId = DB::table('orders')->insertGetId([
                    'user_id' => $user->id,
                    'status' => $status,
                    'total_price' => $totalPrice,
                    'due_date' => $status === 'canceled'
                        ? null
                        : $dueDate->toDateString(),
                    'borrow_days' => $borrowDays,
                    'approved_at' => $approvedAt,
                    'returned_at' => $returnedAt,
                    'delivery_address' =>
                        '[SEED] Damascus - University Street, Building '
                        . ($index + 1),
                    'created_at' => $createdAt,
                    'updated_at' => $createdAt,
                ]);

                // Add first book to order_items
                DB::table('order_items')->insert([
                    'order_id' => $orderId,
                    'book_id' => $firstBook->id,
                    'quantity' => 1,
                    'item_price' => $firstPrice,
                    'created_at' => $createdAt,
                    'updated_at' => $createdAt,
                ]);

                // Add second book to order_items
                DB::table('order_items')->insert([
                    'order_id' => $orderId,
                    'book_id' => $secondBook->id,
                    'quantity' => 1,
                    'item_price' => $secondPrice,
                    'created_at' => $createdAt,
                    'updated_at' => $createdAt,
                ]);
            }
        });



    }
}
