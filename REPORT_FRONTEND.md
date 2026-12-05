# تقرير الواجهة الأمامية (FrontEnd)

## 1. ملخص المشروع

الواجهة مبنية بـFlutter/Dart، وتستهدف تطبيق المكتبة على منصات Flutter المختلفة، مع دعم العربية والإنجليزية. المشروع يحتوي حالياً على شاشات المصادقة وواجهة رئيسية أولية للمستعير، لكنه لا يحتوي بعد على لوحة تحكم للمكتبة ولا يحمّل الكتب والطلبات من الخادم.

## 2. التقنيات والبنية

- Flutter مع Dart SDK المحدد في [FrontEnd/pubspec.yaml](FrontEnd/pubspec.yaml).
- إدارة الحالة عبر Provider، والتنقل عبر GoRouter.
- الاتصال بالخادم عبر Dio في [FrontEnd/lib/services/api_client.dart](FrontEnd/lib/services/api_client.dart).
- حفظ رمز الدخول عبر `flutter_secure_storage` في [FrontEnd/lib/services/secure_storage_service.dart](FrontEnd/lib/services/secure_storage_service.dart).
- الترجمات في [FrontEnd/lib/l10n/intl_ar.arb](FrontEnd/lib/l10n/intl_ar.arb) و[FrontEnd/lib/l10n/intl_en.arb](FrontEnd/lib/l10n/intl_en.arb)، مع ملفات مولّدة في `lib/generated`.
- الألوان والثيم في [FrontEnd/lib/theme/app_colors.dart](FrontEnd/lib/theme/app_colors.dart) و[FrontEnd/lib/theme/app_theme.dart](FrontEnd/lib/theme/app_theme.dart).

## 3. الوظائف الموجودة

### المصادقة

- شاشة تسجيل الدخول تقبل رقم الهاتف أو اسم المستخدم وكلمة المرور.
- شاشة التسجيل تجمع الاسم واسم المستخدم ورقم الهاتف وكلمة المرور وتأكيدها.
- حالات التحميل والأخطاء، وأخطاء التحقق المعادة من الخادم، مع إعادة المحاولة عند أخطاء الشبكة والخادم.
- استعادة الجلسة عند تشغيل التطبيق والتحقق من المستخدم عبر `/me`.
- تسجيل الخروج يمسح الرمز المخزن.
- مصدر الحالة هو [FrontEnd/lib/providers/auth_provider.dart](FrontEnd/lib/providers/auth_provider.dart)، والخدمات في `lib/services/auth_service.dart`.

### واجهة المستعير الحالية

- [FrontEnd/lib/screens/home/home_screen.dart](FrontEnd/lib/screens/home/home_screen.dart) تعرض رصيداً وكتباً مصنفة، وتدعم البحث بالعنوان والتصفية والتفضيل وسلة محلية وتفاصيل الكتاب.
- بيانات هذه الشاشة تجريبية وثابتة في [FrontEnd/lib/data/demo_home_data.dart](FrontEnd/lib/data/demo_home_data.dart). لا تُحمّل الكتب أو المحفظة أو السلة من الـAPI.
- صفحات الطلبات والمفضلة والملف الشخصي والإشعارات غير مكتملة؛ بعضها يعرض رسالة تفيد بإضافتها لاحقاً.
- مكوّنات الواجهة الرئيسية والتنقل موجودة في `lib/widgets/home` و`lib/widgets/main`.

### اللغات والتنقل

- الترجمات العربية والإنجليزية موجودة، كما أن مفاتيح واجهة الاستخدام الحالية مترجمة.
- المسارات الفعلية هي splash وlogin وregister وhome في [FrontEnd/lib/routing/routes.dart](FrontEnd/lib/routing/routes.dart).
- التوجيه الحالي في [FrontEnd/lib/routing/app_router.dart](FrontEnd/lib/routing/app_router.dart) يتحقق من تسجيل الدخول فقط؛ لا يوجه المستخدم حسب دوره ولا يحمي مساراً إدارياً.

## 4. الفجوات ذات الصلة بلوحة التحكم

1. لا توجد شاشة أو route للوحة التحكم أو لإدارة الكتب والطلبات.
2. التطبيق لا يستهلك `/books` حتى الآن؛ نموذج `Book` لا يملك `fromJson`، كما تختلف حقوله عن استجابة الخادم (مثل `categoryId` و`rentalFee`).
3. الخدمة الوحيدة للمصادقة؛ لا توجد خدمات أو مزودات للكتب أو الطلبات أو التقارير.
4. لا توجد وظائف CRUD للكتب، ولا تعديل حالة طلب أو حالة دفع، ولا رسوم بيانية/تقارير.
5. دور المستخدم موجود اختيارياً في `AuthUser.role`، لكن الواجهة لا تستخدمه لإظهار لوحة الإدارة أو منع المستعير من دخولها.
6. السلة والتفضيلات والرصيد تجريبية داخل الذاكرة؛ لا تمثل بيانات محفوظة على الخادم.
7. حقل عنوان الـAPI الافتراضي هو `http://127.0.0.1:8000/api` في [FrontEnd/lib/config/api_config.dart](FrontEnd/lib/config/api_config.dart). يجب ضبط `API_BASE_URL` حسب بيئة التشغيل، خصوصاً عند استخدام محاكي أو جهاز حقيقي.

## 5. توصية عملية لبدء لوحة التحكم

- أضف route ولوحة إدارة منفصلة عن تجربة المستعير. استخدم قيمة الدور المعادة من `/me` لتوجيه `admin` إلى لوحة التحكم، ولحصر صفحات الإدارة على هذا الدور، مع إبقاء تحقق الصلاحية النهائي في الخادم.
- ابدأ بهيكل لوحة متجاوب يضم التنقل الإداري، صفحة ملخص، إدارة الكتب، الطلبات، والتقارير. يمكن إبقاء تطبيق Flutter الحالي واستهداف الويب، لكن يجب اختبار تخطيط الويب منفصلاً عن تخطيط الهاتف.
- أنشئ طبقة بيانات منفصلة وواضحة (نماذج JSON، خدمات Dio، ومزودات/حالة تحميل وخطأ/بيانات) بدلاً من ربط الشاشات مباشرة بطلبات HTTP.
- ابنِ نموذج الكتاب من عقد الـAPI بعد إضافة التصنيف وتثبيت أسماء الحقول. تعامل مع pagination التي يعيدها Laravel.
- اجعل كل شاشة تميز حالات التحميل، والخطأ، والنتيجة الفارغة، والنجاح بعد الحفظ.
- أضف مفاتيح ترجمة للوحة الإدارة، وتحقق من RTL في العربية وLTR في الإنجليزية؛ دعم النص وحده لا يكفي لتغيير اتجاه التخطيط.
- لا تُظهر أزراراً لعمليات غير متاحة بالخادم (مثل تعديل/حذف كتاب أو تغيير حالة الطلب) قبل تنفيذ نقاط الـAPI المقابلة.

## 6. الاختبارات والحالة

- يوجد اختبار واجهة واحد في [FrontEnd/test/widget_test.dart](FrontEnd/test/widget_test.dart)، لكنه يبدو غير متزامن مع الشيفرة الحالية: ينشئ `MyApp` دون `AuthProvider` رغم أن التطبيق يقرأه عند إنشاء الراوتر، كما يتوقع عناوين كتب لا تطابق بيانات `demo_home_data.dart`.
- لا توجد اختبارات واضحة لتدفقات الدخول، استعادة الجلسة، صلاحيات الإدارة، أو تكامل API.
- هذا التقرير يوثق مراجعة الملفات؛ لم تُجرَ تغييرات على الواجهة أو تشغيل للاختبارات.

## 7. الملفات المحورية

- بدء التطبيق والربط: [FrontEnd/lib/main.dart](FrontEnd/lib/main.dart)، [FrontEnd/lib/app.dart](FrontEnd/lib/app.dart).
- المصادقة: [FrontEnd/lib/providers/auth_provider.dart](FrontEnd/lib/providers/auth_provider.dart)، [FrontEnd/lib/services/auth_service.dart](FrontEnd/lib/services/auth_service.dart).
- التنقل: [FrontEnd/lib/routing/app_router.dart](FrontEnd/lib/routing/app_router.dart).
- الشاشة الرئيسية وبياناتها: [FrontEnd/lib/screens/home/home_screen.dart](FrontEnd/lib/screens/home/home_screen.dart)، [FrontEnd/lib/data/demo_home_data.dart](FrontEnd/lib/data/demo_home_data.dart).
- الاتصال بالخادم والترجمة: [FrontEnd/lib/config/api_config.dart](FrontEnd/lib/config/api_config.dart)، [FrontEnd/lib/l10n/intl_ar.arb](FrontEnd/lib/l10n/intl_ar.arb)، [FrontEnd/lib/l10n/intl_en.arb](FrontEnd/lib/l10n/intl_en.arb).

