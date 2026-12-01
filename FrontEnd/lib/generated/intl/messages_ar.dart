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

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addToCart": MessageLookupByLibrary.simpleMessage("أضف إلى السلة"),
    "addToFavorites": MessageLookupByLibrary.simpleMessage("أضف إلى المفضلة"),
    "all": MessageLookupByLibrary.simpleMessage("الكل"),
    "appTitle": MessageLookupByLibrary.simpleMessage("مكتبة الكتب"),
    "availableCopies": m0,
    "bookAddedToCart": m1,
    "bookAuthor": m2,
    "bookCategory": m3,
    "bookRentalFee": m4,
    "bookUnavailable": MessageLookupByLibrary.simpleMessage("غير متوفر"),
    "cart": MessageLookupByLibrary.simpleMessage("السلة"),
    "cartEmpty": MessageLookupByLibrary.simpleMessage("سلتك فارغة."),
    "categoryBooksAddedLater": m5,
    "categoryFiction": MessageLookupByLibrary.simpleMessage("روايات"),
    "categoryHistory": MessageLookupByLibrary.simpleMessage("تاريخ"),
    "categoryLiterature": MessageLookupByLibrary.simpleMessage("أدب"),
    "categoryScience": MessageLookupByLibrary.simpleMessage("علوم"),
    "estimatedTotal": m6,
    "favorites": MessageLookupByLibrary.simpleMessage("المفضلة"),
    "home": MessageLookupByLibrary.simpleMessage("الرئيسية"),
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
    "pageAddedLater": MessageLookupByLibrary.simpleMessage(
      "ستتم إضافة هذه الصفحة في خطوة لاحقة.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("الملف الشخصي"),
    "removeFromCart": MessageLookupByLibrary.simpleMessage("إزالة من السلة"),
    "removeFromFavorites": MessageLookupByLibrary.simpleMessage(
      "إزالة من المفضلة",
    ),
    "searchBooks": MessageLookupByLibrary.simpleMessage("ابحث عن الكتب"),
    "viewAll": MessageLookupByLibrary.simpleMessage("عرض الكل"),
    "walletBalance": MessageLookupByLibrary.simpleMessage("رصيد المحفظة"),
  };
}
