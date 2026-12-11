// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ar';

  static String m0(count) => "النسخ المتوفرة: ${count}";

  static String m1(bookTitle) => "تمت إضافة \"${bookTitle}\" إلى سلتك.";

  static String m2(author) => "المؤلف: ${author}";

  static String m3(category) => "التصنيف: ${category}";

  static String m4(fee) => "أجرة الاستعارة: ${fee}";

  static String m5(category) => "ستظهر جميع كتب ${category} لاحقاً.";

  static String m6(total) => "الإجمالي التقديري: ${total}";

  static String m7(current, last) => "الصفحة ${current} من ${last}";

  static String m8(count) => "إجمالي الكتب: ${count}";

  static String m9(name) => "مرحباً، ${name}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addEditBook": MessageLookupByLibrary.simpleMessage("إضافة / تعديل كتاب"),
    "addNewBook": MessageLookupByLibrary.simpleMessage("إضافة كتاب جديد"),
    "addToCart": MessageLookupByLibrary.simpleMessage("أضف إلى السلة"),
    "addToFavorites": MessageLookupByLibrary.simpleMessage("أضف إلى المفضلة"),
    "adminAccessDenied": MessageLookupByLibrary.simpleMessage(
      "هذا الحساب لا يملك صلاحية الوصول إلى لوحة الإدارة.",
    ),
    "adminAppTitle": MessageLookupByLibrary.simpleMessage("إدارة المكتبة"),
    "adminDashboardComingSoon": MessageLookupByLibrary.simpleMessage(
      "سيتم بناء لوحة الإدارة في الخطوة التالية.",
    ),
    "adminLoginSubtitle": MessageLookupByLibrary.simpleMessage(
      "سجّل الدخول لإدارة لوحة المكتبة.",
    ),
    "adminLoginTitle": MessageLookupByLibrary.simpleMessage(
      "تسجيل دخول المسؤول",
    ),
    "all": MessageLookupByLibrary.simpleMessage("الكل"),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "لديك حساب بالفعل؟",
    ),
    "appTitle": MessageLookupByLibrary.simpleMessage("مكتبة الكتب"),
    "availableCopies": m0,
    "bookAddedToCart": m1,
    "bookAuthor": m2,
    "bookCategory": m3,
    "bookRentalFee": m4,
    "bookUnavailable": MessageLookupByLibrary.simpleMessage("غير متوفر"),
    "booksLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل الكتب. حاول مرة أخرى.",
    ),
    "booksSubtitle": MessageLookupByLibrary.simpleMessage(
      "استعرض الكتب الموجودة في المكتبة.",
    ),
    "booksTitle": MessageLookupByLibrary.simpleMessage("فهرس الكتب"),
    "borrowRequests": MessageLookupByLibrary.simpleMessage("طلبات الاستعارة"),
    "cart": MessageLookupByLibrary.simpleMessage("السلة"),
    "cartEmpty": MessageLookupByLibrary.simpleMessage("سلتك فارغة."),
    "catalogManagement": MessageLookupByLibrary.simpleMessage("إدارة الفهرس"),
    "categoryBooksAddedLater": m5,
    "categoryFiction": MessageLookupByLibrary.simpleMessage("روايات"),
    "categoryHistory": MessageLookupByLibrary.simpleMessage("تاريخ"),
    "categoryLiterature": MessageLookupByLibrary.simpleMessage("أدب"),
    "categoryScience": MessageLookupByLibrary.simpleMessage("علوم"),
    "clearSearch": MessageLookupByLibrary.simpleMessage("مسح البحث"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage(
      "تأكيد كلمة المرور",
    ),
    "createAccount": MessageLookupByLibrary.simpleMessage("إنشاء حساب"),
    "emptyBooks": MessageLookupByLibrary.simpleMessage("لا توجد كتب لعرضها."),
    "estimatedTotal": m6,
    "favorites": MessageLookupByLibrary.simpleMessage("المفضلة"),
    "fullName": MessageLookupByLibrary.simpleMessage("الاسم الكامل"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("إخفاء كلمة المرور"),
    "home": MessageLookupByLibrary.simpleMessage("الرئيسية"),
    "invalidCredentials": MessageLookupByLibrary.simpleMessage(
      "رقم الهاتف أو اسم المستخدم أو كلمة المرور غير صحيحة.",
    ),
    "loadingBooks": MessageLookupByLibrary.simpleMessage("جارٍ تحميل الكتب..."),
    "loginButton": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
    "loginFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تسجيل الدخول. حاول مرة أخرى.",
    ),
    "loginIdentifier": MessageLookupByLibrary.simpleMessage(
      "رقم الهاتف أو اسم المستخدم",
    ),
    "loginSubtitle": MessageLookupByLibrary.simpleMessage(
      "سجّل الدخول للمتابعة إلى المكتبة.",
    ),
    "loginTitle": MessageLookupByLibrary.simpleMessage("مرحباً بعودتك"),
    "logoutButton": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
    "networkError": MessageLookupByLibrary.simpleMessage(
      "تعذّر الاتصال. تحقق من الاتصال وعنوان الخادم.",
    ),
    "nextPage": MessageLookupByLibrary.simpleMessage("الصفحة التالية"),
    "noAccount": MessageLookupByLibrary.simpleMessage("ليس لديك حساب؟"),
    "noBooksMatchSearch": MessageLookupByLibrary.simpleMessage(
      "لا توجد كتب تطابق بحثك.",
    ),
    "noMoreCopiesAvailable": MessageLookupByLibrary.simpleMessage(
      "لا توجد نسخ إضافية متاحة من هذا الكتاب.",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("الإشعارات"),
    "notificationsAddedLater": MessageLookupByLibrary.simpleMessage(
      "ستتم إضافة الإشعارات لاحقاً.",
    ),
    "openCart": MessageLookupByLibrary.simpleMessage("فتح السلة"),
    "orders": MessageLookupByLibrary.simpleMessage("الطلبات"),
    "outOfStock": MessageLookupByLibrary.simpleMessage("نفدت الكمية"),
    "pageAddedLater": MessageLookupByLibrary.simpleMessage(
      "ستتم إضافة هذه الصفحة في خطوة لاحقة.",
    ),
    "pageIndicator": m7,
    "password": MessageLookupByLibrary.simpleMessage("كلمة المرور"),
    "passwordTooShort": MessageLookupByLibrary.simpleMessage(
      "يجب ألا تقل كلمة المرور عن 8 أحرف.",
    ),
    "passwordsDoNotMatch": MessageLookupByLibrary.simpleMessage(
      "كلمتا المرور غير متطابقتين.",
    ),
    "phoneInvalid": MessageLookupByLibrary.simpleMessage(
      "أدخل 10 أرقام بالضبط.",
    ),
    "phoneNumber": MessageLookupByLibrary.simpleMessage("رقم الهاتف"),
    "previousPage": MessageLookupByLibrary.simpleMessage("الصفحة السابقة"),
    "profile": MessageLookupByLibrary.simpleMessage("الملف الشخصي"),
    "registerButton": MessageLookupByLibrary.simpleMessage("إنشاء حساب"),
    "registerSubtitle": MessageLookupByLibrary.simpleMessage(
      "أدخل بياناتك للانضمام إلى المكتبة.",
    ),
    "registerTitle": MessageLookupByLibrary.simpleMessage("أنشئ حسابك"),
    "registrationFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر إنشاء الحساب. تحقق من بياناتك وحاول مرة أخرى.",
    ),
    "removeFromCart": MessageLookupByLibrary.simpleMessage("إزالة من السلة"),
    "removeFromFavorites": MessageLookupByLibrary.simpleMessage(
      "إزالة من المفضلة",
    ),
    "rentPriceLabel": MessageLookupByLibrary.simpleMessage("رسوم الاستعارة"),
    "requiredField": MessageLookupByLibrary.simpleMessage("هذا الحقل مطلوب."),
    "retry": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "searchBooks": MessageLookupByLibrary.simpleMessage("ابحث عن الكتب"),
    "serverError": MessageLookupByLibrary.simpleMessage(
      "الخادم غير متاح مؤقتاً. حاول مرة أخرى.",
    ),
    "sessionExpired": MessageLookupByLibrary.simpleMessage(
      "انتهت صلاحية جلستك. سجّل الدخول مجدداً للمتابعة.",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("إظهار كلمة المرور"),
    "switchToArabic": MessageLookupByLibrary.simpleMessage("العربية"),
    "switchToEnglish": MessageLookupByLibrary.simpleMessage("الإنجليزية"),
    "timeoutError": MessageLookupByLibrary.simpleMessage(
      "انتهت مهلة الطلب. حاول مرة أخرى.",
    ),
    "totalBooks": m8,
    "unexpectedError": MessageLookupByLibrary.simpleMessage(
      "حدث خطأ. حاول مرة أخرى.",
    ),
    "userActivityReport": MessageLookupByLibrary.simpleMessage(
      "تقارير نشاط المستخدمين",
    ),
    "username": MessageLookupByLibrary.simpleMessage("اسم المستخدم"),
    "usernameHelp": MessageLookupByLibrary.simpleMessage(
      "اسم فريد لتسجيل الدخول: من 3 إلى 30 حرفاً إنجليزياً صغيراً أو رقماً أو شرطة سفلية.",
    ),
    "usernameInvalid": MessageLookupByLibrary.simpleMessage(
      "استخدم من 3 إلى 30 حرفاً إنجليزياً صغيراً أو رقماً أو شرطة سفلية.",
    ),
    "usersAndWallets": MessageLookupByLibrary.simpleMessage(
      "إدارة المستخدمين والمحافظ",
    ),
    "viewAll": MessageLookupByLibrary.simpleMessage("عرض الكل"),
    "walletBalance": MessageLookupByLibrary.simpleMessage("رصيد المحفظة"),
    "welcomeAdmin": m9,
  };
}
