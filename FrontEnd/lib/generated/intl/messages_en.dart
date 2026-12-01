// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(count) => "Available copies: ${count}";

  static String m1(bookTitle) => "Added \"${bookTitle}\" to your cart.";

  static String m2(author) => "Author: ${author}";

  static String m3(category) => "Category: ${category}";

  static String m4(fee) => "Rental fee: ${fee}";

  static String m5(category) => "All ${category} books will be shown later.";

  static String m6(total) => "Estimated total: ${total}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addToCart": MessageLookupByLibrary.simpleMessage("Add to cart"),
    "addToFavorites": MessageLookupByLibrary.simpleMessage("Add to favorites"),
    "all": MessageLookupByLibrary.simpleMessage("All"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Book Library"),
    "availableCopies": m0,
    "bookAddedToCart": m1,
    "bookAuthor": m2,
    "bookCategory": m3,
    "bookRentalFee": m4,
    "bookUnavailable": MessageLookupByLibrary.simpleMessage("Unavailable"),
    "cart": MessageLookupByLibrary.simpleMessage("Cart"),
    "cartEmpty": MessageLookupByLibrary.simpleMessage("Your cart is empty."),
    "categoryBooksAddedLater": m5,
    "categoryFiction": MessageLookupByLibrary.simpleMessage("Fiction"),
    "categoryHistory": MessageLookupByLibrary.simpleMessage("History"),
    "categoryLiterature": MessageLookupByLibrary.simpleMessage("Literature"),
    "categoryScience": MessageLookupByLibrary.simpleMessage("Science"),
    "estimatedTotal": m6,
    "favorites": MessageLookupByLibrary.simpleMessage("Favorites"),
    "home": MessageLookupByLibrary.simpleMessage("Home"),
    "noBooksMatchSearch": MessageLookupByLibrary.simpleMessage(
      "No books match your search.",
    ),
    "noMoreCopiesAvailable": MessageLookupByLibrary.simpleMessage(
      "No more copies of this book are available.",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "notificationsAddedLater": MessageLookupByLibrary.simpleMessage(
      "Notifications will be added later.",
    ),
    "openCart": MessageLookupByLibrary.simpleMessage("Open cart"),
    "orders": MessageLookupByLibrary.simpleMessage("Orders"),
    "pageAddedLater": MessageLookupByLibrary.simpleMessage(
      "This page will be added in a later step.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "removeFromCart": MessageLookupByLibrary.simpleMessage("Remove from cart"),
    "removeFromFavorites": MessageLookupByLibrary.simpleMessage(
      "Remove from favorites",
    ),
    "searchBooks": MessageLookupByLibrary.simpleMessage("Search books"),
    "viewAll": MessageLookupByLibrary.simpleMessage("View all"),
    "walletBalance": MessageLookupByLibrary.simpleMessage("Wallet balance"),
  };
}
