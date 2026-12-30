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

  static String m1(author) => "المؤلف: ${author}";

  static String m2(count) => "عدد مرات الاستعارة: ${count}";

  static String m3(id) => "هل أنت متأكد من إلغاء الطلب رقم ${id}؟";

  static String m4(count) => "المحدد: ${count} / 3";

  static String m5(count) => "تم اختيار ${count}/3";

  static String m6(count) => "${count} أيام";

  static String m7(bookTitle) =>
      "سيتم تصفير أعداد نسخ كتاب \"${bookTitle}\". لا يمكن حذف الكتب التي لديها نسخ مستعارة.";

  static String m8(count) => "تم (${count})";

  static String m9(amount) => "${amount} ل.س";

  static String m10(id) => "تأكيد استلام الطلب رقم ${id}؟";

  static String m11(id) =>
      "تأكيد إرجاع الطلب رقم ${id} وإعادة نسخه إلى المكتبة؟";

  static String m12(id) => "الطلب رقم ${id}";

  static String m13(current, last) => "الصفحة ${current} من ${last}";

  static String m14(id) =>
      "إرسال الطلب رقم ${id}؟ سيتم خصم المبلغ من محفظة المستعير وحجز النسخ.";

  static String m15(count) => "إجمالي الكتب: ${count}";

  static String m16(count) => "إجمالي المستخدمين: ${count}";

  static String m17(count) => "${count} مستخدمين في الصفحة";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addCategory": MessageLookupByLibrary.simpleMessage("إضافة"),
    "addEditBook": MessageLookupByLibrary.simpleMessage("إضافة / تعديل كتاب"),
    "addFunds": MessageLookupByLibrary.simpleMessage("إضافة رصيد"),
    "addNewBook": MessageLookupByLibrary.simpleMessage("إضافة كتاب جديد"),
    "address": MessageLookupByLibrary.simpleMessage("العنوان"),
    "adminAccessDenied": MessageLookupByLibrary.simpleMessage(
      "هذا الحساب لا يملك صلاحية الوصول إلى لوحة الإدارة.",
    ),
    "adminAppTitle": MessageLookupByLibrary.simpleMessage("إدارة المكتبة"),
    "adminLoginSubtitle": MessageLookupByLibrary.simpleMessage(
      "سجّل الدخول لإدارة لوحة المكتبة.",
    ),
    "adminLoginTitle": MessageLookupByLibrary.simpleMessage(
      "تسجيل دخول المسؤول",
    ),
    "all": MessageLookupByLibrary.simpleMessage("الكل"),
    "availableCopies": m0,
    "bookAuthor": m1,
    "bookAuthorNameEnglish": MessageLookupByLibrary.simpleMessage(
      "اسم المؤلف (بالإنجليزية)",
    ),
    "bookCategoriesHint": MessageLookupByLibrary.simpleMessage(
      "اختر حتى 3 تصنيفات. ستظهر التصنيفات المختارة أدناه.",
    ),
    "bookCategoryLabel": MessageLookupByLibrary.simpleMessage("تصنيف الكتاب"),
    "bookCreateFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّرت إضافة الكتاب. تحقق من البيانات وحاول مرة أخرى.",
    ),
    "bookCreated": MessageLookupByLibrary.simpleMessage(
      "تمت إضافة الكتاب بنجاح.",
    ),
    "bookDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر حذف الكتاب. حاول مرة أخرى.",
    ),
    "bookDeleteHasBorrowedCopies": MessageLookupByLibrary.simpleMessage(
      "لا يمكن حذف هذا الكتاب ما دامت لديه نسخ مستعارة.",
    ),
    "bookDeleted": MessageLookupByLibrary.simpleMessage(
      "تم تصفير أعداد نسخ الكتاب.",
    ),
    "bookDescriptionAr": MessageLookupByLibrary.simpleMessage(
      "وصف الكتاب بالعربية",
    ),
    "bookDescriptionEn": MessageLookupByLibrary.simpleMessage(
      "وصف الكتاب بالإنجليزية",
    ),
    "bookDetailsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل بيانات الكتاب. حاول مرة أخرى.",
    ),
    "bookTitleAr": MessageLookupByLibrary.simpleMessage(
      "عنوان الكتاب بالعربية",
    ),
    "bookTitleEn": MessageLookupByLibrary.simpleMessage(
      "عنوان الكتاب بالإنجليزية",
    ),
    "bookUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديث الكتاب. تحقق من البيانات وحاول مرة أخرى.",
    ),
    "bookUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث الكتاب بنجاح.",
    ),
    "bookValidationFailed": MessageLookupByLibrary.simpleMessage(
      "تحقق من بيانات الكتاب المدخلة.",
    ),
    "books": MessageLookupByLibrary.simpleMessage("الكتب"),
    "booksLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل الكتب. حاول مرة أخرى.",
    ),
    "booksTitle": MessageLookupByLibrary.simpleMessage("فهرس الكتب"),
    "borrowDuration": MessageLookupByLibrary.simpleMessage("مدة الاستعارة"),
    "borrowRequests": MessageLookupByLibrary.simpleMessage("طلبات الاستعارة"),
    "borrowStatisticsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل إحصاءات الاستعارة.",
    ),
    "borrowedBooksThisMonth": MessageLookupByLibrary.simpleMessage(
      "إجمالي كتب هذا الشهر",
    ),
    "borrowedCount": m2,
    "borrower": MessageLookupByLibrary.simpleMessage("المستعير"),
    "borrowingDate": MessageLookupByLibrary.simpleMessage("تاريخ الاستعارة"),
    "cancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
    "cancelOrderAction": MessageLookupByLibrary.simpleMessage("إلغاء الطلب"),
    "cancelOrderConfirmation": m3,
    "cancelOrderTitle": MessageLookupByLibrary.simpleMessage(
      "إلغاء هذا الطلب؟",
    ),
    "canceled": MessageLookupByLibrary.simpleMessage("ملغى"),
    "catalogManagement": MessageLookupByLibrary.simpleMessage("إدارة الفهرس"),
    "categoriesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل التصنيفات.",
    ),
    "categoryDialogSelectedCount": m4,
    "categoryFieldSelectedCount": m5,
    "chooseCoverImage": MessageLookupByLibrary.simpleMessage(
      "اختيار صورة الغلاف",
    ),
    "chooseUserPrompt": MessageLookupByLibrary.simpleMessage(
      "اختر مستخدماً لعرض سجل استعاراته.",
    ),
    "clear": MessageLookupByLibrary.simpleMessage("مسح"),
    "clearSearch": MessageLookupByLibrary.simpleMessage("مسح البحث"),
    "copiesChangeLabel": MessageLookupByLibrary.simpleMessage(
      "تغيير عدد النسخ (+/-)",
    ),
    "copyReductionFailed": MessageLookupByLibrary.simpleMessage(
      "لا يمكن تقليل النسخ إلى أقل من عدد النسخ المستعارة حالياً.",
    ),
    "coverImageTitle": MessageLookupByLibrary.simpleMessage("صورة غلاف الكتاب"),
    "coverImageUploadHint": MessageLookupByLibrary.simpleMessage(
      "اختر صورة للغلاف من جهازك",
    ),
    "createBook": MessageLookupByLibrary.simpleMessage("حفظ الكتاب"),
    "creatingBook": MessageLookupByLibrary.simpleMessage("جارٍ حفظ الكتاب..."),
    "currentlyBorrowedBooks": MessageLookupByLibrary.simpleMessage(
      "الكتب المستعارة حالياً",
    ),
    "daysCount": m6,
    "decreaseCopies": MessageLookupByLibrary.simpleMessage("إنقاص عدد النسخ"),
    "deleteBookAction": MessageLookupByLibrary.simpleMessage("حذف"),
    "deleteBookConfirmation": m7,
    "deleteBookTitle": MessageLookupByLibrary.simpleMessage("حذف الكتاب؟"),
    "dismiss": MessageLookupByLibrary.simpleMessage("إخفاء"),
    "doneSelectingCategories": m8,
    "dueDate": MessageLookupByLibrary.simpleMessage("تاريخ الاستحقاق"),
    "editBook": MessageLookupByLibrary.simpleMessage("تعديل الكتاب"),
    "emptyBooks": MessageLookupByLibrary.simpleMessage("لا توجد كتب لعرضها."),
    "fees": MessageLookupByLibrary.simpleMessage("الرسوم"),
    "formattedBalance": m9,
    "fromDate": MessageLookupByLibrary.simpleMessage("من"),
    "generalNotification": MessageLookupByLibrary.simpleMessage("إشعار"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("إخفاء كلمة المرور"),
    "imageReadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّرت قراءة الصورة المحددة.",
    ),
    "imageTooLarge": MessageLookupByLibrary.simpleMessage(
      "يجب ألا يتجاوز حجم الصورة 2 ميغابايت.",
    ),
    "increaseCopies": MessageLookupByLibrary.simpleMessage("زيادة عدد النسخ"),
    "invalidCopies": MessageLookupByLibrary.simpleMessage(
      "أدخل عدداً صحيحاً أكبر من صفر.",
    ),
    "invalidCopiesChange": MessageLookupByLibrary.simpleMessage(
      "أدخل عدداً صحيحاً.",
    ),
    "invalidCredentials": MessageLookupByLibrary.simpleMessage(
      "رقم الهاتف أو اسم المستخدم أو كلمة المرور غير صحيحة.",
    ),
    "invalidRentPrice": MessageLookupByLibrary.simpleMessage(
      "أدخل رسوماً صحيحة غير سالبة.",
    ),
    "loadingBooks": MessageLookupByLibrary.simpleMessage("جارٍ تحميل الكتب..."),
    "loadingBorrowStatistics": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحميل إحصاءات الاستعارة...",
    ),
    "loadingOrders": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحميل طلبات الاستعارة...",
    ),
    "loadingUsers": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحميل المستخدمين...",
    ),
    "loginButton": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
    "loginFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تسجيل الدخول. حاول مرة أخرى.",
    ),
    "loginIdentifier": MessageLookupByLibrary.simpleMessage(
      "رقم الهاتف أو اسم المستخدم",
    ),
    "logoutButton": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
    "markAllNotificationsRead": MessageLookupByLibrary.simpleMessage(
      "تعليم الكل كمقروء",
    ),
    "markNotificationRead": MessageLookupByLibrary.simpleMessage(
      "تعليم كمقروء",
    ),
    "markReceived": MessageLookupByLibrary.simpleMessage("تأكيد الاستلام"),
    "markReceivedConfirmation": m10,
    "markReceivedTitle": MessageLookupByLibrary.simpleMessage(
      "تأكيد الاستلام؟",
    ),
    "markReturned": MessageLookupByLibrary.simpleMessage("تأكيد الإرجاع"),
    "markReturnedConfirmation": m11,
    "markReturnedTitle": MessageLookupByLibrary.simpleMessage("تأكيد الإرجاع؟"),
    "networkError": MessageLookupByLibrary.simpleMessage(
      "تعذّر الاتصال. تحقق من الاتصال وعنوان الخادم.",
    ),
    "newBorrowRequest": MessageLookupByLibrary.simpleMessage(
      "طلب استعارة جديد",
    ),
    "nextPage": MessageLookupByLibrary.simpleMessage("الصفحة التالية"),
    "noBooksMatchSearch": MessageLookupByLibrary.simpleMessage(
      "لا توجد كتب تطابق بحثك.",
    ),
    "noBorrowedBooksThisMonth": MessageLookupByLibrary.simpleMessage(
      "لا توجد بيانات استعارة لهذا الشهر.",
    ),
    "noCategoriesAvailable": MessageLookupByLibrary.simpleMessage(
      "لا توجد تصنيفات متاحة.",
    ),
    "noMatchingCategories": MessageLookupByLibrary.simpleMessage(
      "لا توجد تصنيفات مطابقة.",
    ),
    "noNotifications": MessageLookupByLibrary.simpleMessage(
      "لا توجد إشعارات لعرضها.",
    ),
    "noOrdersToShow": MessageLookupByLibrary.simpleMessage(
      "لا توجد طلبات لعرضها.",
    ),
    "noUserOrders": MessageLookupByLibrary.simpleMessage(
      "لا توجد طلبات استعارة لهذا المستخدم.",
    ),
    "noUsers": MessageLookupByLibrary.simpleMessage("لا يوجد مستخدمون لعرضهم."),
    "noUsersMatchSearch": MessageLookupByLibrary.simpleMessage(
      "لا يوجد مستخدمون يطابقون بحثك.",
    ),
    "notAvailable": MessageLookupByLibrary.simpleMessage("غير متوفر"),
    "notifications": MessageLookupByLibrary.simpleMessage("الإشعارات"),
    "notificationsAddedLater": MessageLookupByLibrary.simpleMessage(
      "ستتم إضافة الإشعارات لاحقاً.",
    ),
    "notificationsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل الإشعارات. حاول مرة أخرى.",
    ),
    "notificationsMarkedRead": MessageLookupByLibrary.simpleMessage(
      "تم تعليم الإشعارات كمقروءة.",
    ),
    "operations": MessageLookupByLibrary.simpleMessage("العمليات"),
    "orderCanceled": MessageLookupByLibrary.simpleMessage(
      "تم إلغاء الطلب بنجاح.",
    ),
    "orderMarkedReceived": MessageLookupByLibrary.simpleMessage(
      "تم تأكيد استلام الطلب.",
    ),
    "orderMarkedReturned": MessageLookupByLibrary.simpleMessage(
      "تم تأكيد إرجاع الطلب.",
    ),
    "orderNumber": m12,
    "orderSent": MessageLookupByLibrary.simpleMessage("تم إرسال الطلب بنجاح."),
    "orderUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديث هذا الطلب. حاول مرة أخرى.",
    ),
    "ordersLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل طلبات الاستعارة. حاول مرة أخرى.",
    ),
    "outOfStock": MessageLookupByLibrary.simpleMessage("نفدت الكمية"),
    "pageAddedLater": MessageLookupByLibrary.simpleMessage(
      "ستتم إضافة هذه الصفحة في خطوة لاحقة.",
    ),
    "pageIndicator": m13,
    "paid": MessageLookupByLibrary.simpleMessage("مدفوع"),
    "partially_paid": MessageLookupByLibrary.simpleMessage("مدفوع جزئياً"),
    "password": MessageLookupByLibrary.simpleMessage("كلمة المرور"),
    "paymentStatus": MessageLookupByLibrary.simpleMessage("حالة الدفع"),
    "phoneNumber": MessageLookupByLibrary.simpleMessage("رقم الهاتف"),
    "preparing": MessageLookupByLibrary.simpleMessage("قيد التحضير"),
    "previousPage": MessageLookupByLibrary.simpleMessage("الصفحة السابقة"),
    "readNotification": MessageLookupByLibrary.simpleMessage("مقروء"),
    "received": MessageLookupByLibrary.simpleMessage("مستلم"),
    "remainingAmount": MessageLookupByLibrary.simpleMessage("المبلغ المتبقي"),
    "removeCoverImage": MessageLookupByLibrary.simpleMessage(
      "إزالة صورة الغلاف",
    ),
    "rentPriceLabel": MessageLookupByLibrary.simpleMessage("رسوم الاستعارة"),
    "rentPricePerDayLabel": MessageLookupByLibrary.simpleMessage(
      "رسوم الاستعارة",
    ),
    "requestColumn": MessageLookupByLibrary.simpleMessage("الطلب"),
    "requestStatus": MessageLookupByLibrary.simpleMessage("حالة الطلب"),
    "requiredField": MessageLookupByLibrary.simpleMessage("هذا الحقل مطلوب."),
    "retry": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "returnDate": MessageLookupByLibrary.simpleMessage("تاريخ الإرجاع"),
    "returned": MessageLookupByLibrary.simpleMessage("مرجع"),
    "searchBooks": MessageLookupByLibrary.simpleMessage("ابحث عن الكتب"),
    "searchCategories": MessageLookupByLibrary.simpleMessage("ابحث عن تصنيف"),
    "searchUsers": MessageLookupByLibrary.simpleMessage(
      "ابحث عن مستخدم بالاسم...",
    ),
    "selectBookCategory": MessageLookupByLibrary.simpleMessage(
      "اختر تصنيفاً واحداً على الأقل.",
    ),
    "selectUser": MessageLookupByLibrary.simpleMessage("اختر المستخدم"),
    "send": MessageLookupByLibrary.simpleMessage("إرسال"),
    "sendOrderConfirmation": m14,
    "sendOrderTitle": MessageLookupByLibrary.simpleMessage("إرسال هذا الطلب؟"),
    "sent": MessageLookupByLibrary.simpleMessage("مرسل"),
    "serverError": MessageLookupByLibrary.simpleMessage(
      "الخادم غير متاح مؤقتاً. حاول مرة أخرى.",
    ),
    "sessionExpired": MessageLookupByLibrary.simpleMessage(
      "انتهت صلاحية جلستك. سجّل الدخول مجدداً للمتابعة.",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("إظهار كلمة المرور"),
    "switchToArabic": MessageLookupByLibrary.simpleMessage("العربية"),
    "switchToEnglish": MessageLookupByLibrary.simpleMessage("English"),
    "timeoutError": MessageLookupByLibrary.simpleMessage(
      "انتهت مهلة الطلب. حاول مرة أخرى.",
    ),
    "toDate": MessageLookupByLibrary.simpleMessage("إلى"),
    "topBorrowedBooksThisMonth": MessageLookupByLibrary.simpleMessage(
      "الكتب الأكثر استعارة هذا الشهر",
    ),
    "total": MessageLookupByLibrary.simpleMessage("الإجمالي"),
    "totalBooks": m15,
    "totalCopiesLabel": MessageLookupByLibrary.simpleMessage("عدد النسخ"),
    "totalUsers": m16,
    "undefinedAddress": MessageLookupByLibrary.simpleMessage("غير محدد"),
    "unknownBook": MessageLookupByLibrary.simpleMessage("كتاب غير معروف"),
    "unpaid": MessageLookupByLibrary.simpleMessage("غير مدفوع"),
    "unreadNotification": MessageLookupByLibrary.simpleMessage("غير مقروء"),
    "updateBook": MessageLookupByLibrary.simpleMessage("تحديث الكتاب"),
    "updatingBook": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحديث الكتاب...",
    ),
    "userActivityReport": MessageLookupByLibrary.simpleMessage(
      "تقارير نشاط المستخدمين",
    ),
    "userBorrowHistory": MessageLookupByLibrary.simpleMessage("سجل الاستعارات"),
    "userName": MessageLookupByLibrary.simpleMessage("اسم المستخدم"),
    "usersAndWallets": MessageLookupByLibrary.simpleMessage(
      "إدارة المستخدمين والمحافظ",
    ),
    "usersLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل المستخدمين. حاول مرة أخرى.",
    ),
    "usersOnPage": m17,
    "walletBalance": MessageLookupByLibrary.simpleMessage("رصيد المحفظة"),
    "walletFundAmount": MessageLookupByLibrary.simpleMessage("المبلغ"),
    "walletFundFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّرت إضافة الرصيد. تحقق من المبلغ وحاول مرة أخرى.",
    ),
    "walletFundInvalidAmount": MessageLookupByLibrary.simpleMessage(
      "أدخل مبلغاً موجباً لا يتجاوز منزلتين عشريتين.",
    ),
    "walletFundSuccess": MessageLookupByLibrary.simpleMessage(
      "تمت إضافة الرصيد بنجاح.",
    ),
    "walletFundTitle": MessageLookupByLibrary.simpleMessage(
      "إضافة رصيد إلى المحفظة",
    ),
  };
}
