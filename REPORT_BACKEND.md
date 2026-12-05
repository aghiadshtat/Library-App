# تقرير الواجهة الخلفية (BackEnd)

## 1. ملخص المشروع

الخلفية مبنية باستخدام Laravel 13 وPHP 8.3، وواجهتها الأساسية REST API ضمن `routes/api.php`. تستخدم Sanctum لرموز API وقاعدة SQLite في نسخة المشروع الحالية. النماذج تغطي المستخدمين والأدوار والكتب والمحفظة وطلبات الاستعارة وعناصر الطلب.

## 2. البنية والتقنيات

- إعداد الحزم وإصدارات PHP/Laravel في [BackEnd/composer.json](BackEnd/composer.json).
- المسارات في [BackEnd/routes/api.php](BackEnd/routes/api.php).
- المصادقة وخدمات الكتب في [BackEnd/app/Services/AuthService.php](BackEnd/app/Services/AuthService.php) و[BackEnd/app/Services/BookService.php](BackEnd/app/Services/BookService.php).
- وحدات التحكم: `app/Http/Controllers`.
- التحقق من المدخلات: `app/Http/Requests`.
- تنسيق استجابات الكتب: `app/Http/Resources`.
- إنشاء الجداول: `database/migrations`.
- الأدوار: `admin` و`user` في [BackEnd/app/Enums/UserRole.php](BackEnd/app/Enums/UserRole.php).

## 3. النماذج والبيانات

- **User:** الاسم، اسم مستخدم فريد، هاتف من 10 أرقام، كلمة مرور، دور، وبيانات التحقق من الهاتف. كلمة المرور مخفية/مشفرة، والدور مخزن كـenum.
- **Book:** العنوان، المؤلف، الوصف، سعر الاستعارة، صورة اختيارية، إجمالي النسخ والنسخ المتاحة. لا يوجد عمود أو علاقة للتصنيف حالياً.
- **BorrowingOrder:** المستخدم، حالة الطلب، السعر الإجمالي، تاريخ إرجاع واحد للطلب، وأوقات الاعتماد والإرجاع.
- **BorrowingItem:** الكتاب والكمية وسعر الاستعارة عند الطلب. لا يحتوي تاريخ إرجاع خاصاً بكل كتاب.
- **Wallet:** رصيد واحد لكل مستخدم غير إداري؛ ينشأ تلقائياً للمستخدم عند إنشائه.
- قيم الحالات في [BackEnd/app/Enums/OrderStatus.php](BackEnd/app/Enums/OrderStatus.php): `preparing`, `sent`, `received`, `returned`, `canceled`.

## 4. المسارات المتاحة حالياً

| المسار | الوصول | الوظيفة والحالة |
|---|---|---|
| `POST /api/register` | عام | إنشاء حساب بدور مستعير وإصدار token. |
| `POST /api/login` | عام | دخول باستخدام الهاتف أو اسم المستخدم وإصدار token. |
| `POST /api/logout` | مصادق | حذف token الحالي. |
| `GET /api/me` | مصادق | إرجاع المستخدم الحالي، بما فيه الدور. |
| `GET /api/books` | عام | قائمة كتب بترقيم صفحات من 10 عناصر؛ الـresource لا يعيد كل حقول الكتاب. |
| `GET /api/books/{book}` | عام | عرض كتاب واحد. |
| `POST /api/books` | admin | إضافة كتاب؛ يتطلب العنوان والمؤلف والوصف والسعر وإجمالي النسخ، والصورة اختيارية. تُضبط النسخ المتاحة لتساوي الإجمالي عند الإنشاء. |
| `GET /api/borrowing-orders` | admin | عرض الطلبات مع المستخدم والعناصر والكتب، بترقيم صفحات من 10. |
| `GET /api/my-borrowing-orders` | user | عرض طلبات المستعير الحالي. |
| `POST /api/borrowing-orders` | user | المسار موجود لكن `store()` فارغة وغير منفذة. |
| `GET /api/users/{user}/borrowing-orders` | مصادق + Policy | عرض طلبات مستخدم بعينه؛ المالك أو admin. |
| `GET /api/borrowing-orders/{borrowingOrder}` | مصادق + Policy | عرض طلب بعينه؛ المالك أو admin. |

تطبيق صلاحيات الإدارة عبر `EnsureUserIsAdmin`، وصلاحيات المستعير عبر `EnsureUserIsBorrower`، بينما سياسات العرض في `BorrowingOrderPolicy` و`UserPolicy`.

## 5. ما هو منفذ وما ينقص وفق احتياجات التطبيق

### المنفذ جزئياً

- تسجيل ودخول وخروج مستخدمين، واستعمال Sanctum.
- إنشاء كتاب من قبل admin، مع رفع صورة اختيارية إلى قرص `public`.
- قراءة قائمة الكتب وتفاصيلها.
- نماذج أولية للطلبات وعلاقاتها، وعرض قوائم الطلبات.
- pagination أساسي للقوائم.

### النواقص التي تمنع إكمال لوحة الإدارة وتجربة الاستعارة

1. **التصنيفات:** لا يوجد جدول أو نموذج أو حقل تصنيف للكتاب، رغم أن متطلبات المشروع تعتمد التصنيف في الإضافة والتصفح والبحث.
2. **إدارة المخزون:** لا توجد نقاط API لتعديل الكتب أو حذفها. ولا توجد معاملة تنقص النسخ تلقائياً عندما تتحول حالة الطلب إلى `sent`.
3. **الطلبات:** `store()` غير منفذة، ولا توجد نقطة لتغيير حالة الطلب. تاريخ الإرجاع مسجل على مستوى الطلب فقط بينما المطلوب تاريخ لكل كتاب.
4. **الدفع:** لا يوجد حقل أو enum أو endpoint لحالة الدفع (مدفوع/غير مدفوع).
5. **قائمة الكتب:** `BookCollectionResource` يعيد حقولاً أقل من تفاصيل الكتاب، ولا يشمل الوصف أو التصنيف أو كمية المخزون. لا توجد فلاتر بحث/تصنيف أو فرز موثقة.
6. **توافق الحقول:** الواجهة الحالية تستخدم `rentalFee` و`categoryId`، بينما API يعيد `borrow_price` ولا يوفّر category. يجب توحيد العقد قبل ربط البيانات.
7. **التقارير:** لا توجد نقاط إحصاء أو تقارير بعدد الكتب المستعارة والطلبات ضمن فترة زمنية.
8. **الإشعارات والمفضلة:** لا تظهر بنية أو نقاط API لها حالياً.
9. **اختبارات الأعمال:** الاختبارات الحالية في `BackEnd/tests` أمثلة افتراضية فقط؛ لا توجد تغطية واضحة للمصادقة والصلاحيات والمخزون والطلبات.

## 6. توصيات تنفيذ الخادم بالترتيب

1. تثبيت عقد بيانات الكتاب وإضافة التصنيفات (حقول/علاقة وقواعد التحقق)، ثم تحديث موارد القائمة والتفاصيل.
2. إضافة عمليات الإدارة المطلوبة للكتب، مع التحقق من دور admin والتحقق من الملفات/المدخلات.
3. تنفيذ إنشاء الطلب داخل DB transaction والتحقق من توافر النسخ، وإسناد تواريخ الإرجاع حسب التصميم المعتمد.
4. إضافة عملية تغيير حالة الطلب وحالة الدفع بصلاحيات محددة. يجب أن يكون خصم المخزون ذرياً ومحمياً من الخصم المكرر عند انتقال الحالة إلى `sent`.
5. توفير endpoints بفلاتر pagination للوحة التحكم، ثم تقارير محددة بفترة زمنية.
6. كتابة feature tests لدور admin والمستعير، التحقق من الحالات، التكرار، حدود المخزون، ونتائج التقارير.

هذه توصيات للفجوات وليست وصفاً لوظائف موجودة. يجب عدم اعتبار عمليات الطلب أو تحديث المخزون جاهزة حتى تُنفذ وتُختبر.

## 7. ملاحظات تشغيل واختبار

- تعليمات README الحالية تذكر `composer install` وتهيئة المفتاح و`php artisan migrate --seed` و`php artisan serve`.
- قاعدة البيانات المضمّنة SQLite، كما أن `phpunit.xml` يهيئ SQLite داخل الذاكرة للاختبارات.
- [BackEnd/database/seeders/DatabaseSeeder.php](BackEnd/database/seeders/DatabaseSeeder.php) ينشئ مستخدم admin ومستخدم مستعير محليين؛ لا ينبغي استخدام بيانات seed الافتراضية كحسابات إنتاجية.
- الاختبارات الحالية لا تختبر تدفقات العمل المذكورة أعلاه؛ لم تُشغّل اختبارات في إعداد هذا التقرير.

## 8. الملفات المحورية

- المسارات: [BackEnd/routes/api.php](BackEnd/routes/api.php).
- المصادقة: [BackEnd/app/Http/Controllers/AuthController.php](BackEnd/app/Http/Controllers/AuthController.php)، [BackEnd/app/Services/AuthService.php](BackEnd/app/Services/AuthService.php).
- الكتب: [BackEnd/app/Http/Controllers/BookController.php](BackEnd/app/Http/Controllers/BookController.php)، [BackEnd/app/Services/BookService.php](BackEnd/app/Services/BookService.php)، [BackEnd/app/Http/Requests/StoreBookRequest.php](BackEnd/app/Http/Requests/StoreBookRequest.php).
- الطلبات: [BackEnd/app/Http/Controllers/BorrowingOrderController.php](BackEnd/app/Http/Controllers/BorrowingOrderController.php)، [BackEnd/app/Enums/OrderStatus.php](BackEnd/app/Enums/OrderStatus.php).
- الصلاحيات والبيانات: `BackEnd/app/Http/Middleware` و`BackEnd/app/Policies` و`BackEnd/database/migrations`.

