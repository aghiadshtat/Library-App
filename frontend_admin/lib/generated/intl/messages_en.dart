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

  static String m7(name) => "Welcome, ${name}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addToCart": MessageLookupByLibrary.simpleMessage("Add to cart"),
    "addToFavorites": MessageLookupByLibrary.simpleMessage("Add to favorites"),
    "adminAccessDenied": MessageLookupByLibrary.simpleMessage(
      "This account does not have administrator access.",
    ),
    "adminAppTitle": MessageLookupByLibrary.simpleMessage("Library Admin"),
    "adminDashboardComingSoon": MessageLookupByLibrary.simpleMessage(
      "The admin dashboard will be built in the next step.",
    ),
    "adminLoginSubtitle": MessageLookupByLibrary.simpleMessage(
      "Sign in to manage the library dashboard.",
    ),
    "adminLoginTitle": MessageLookupByLibrary.simpleMessage(
      "Administrator sign in",
    ),
    "all": MessageLookupByLibrary.simpleMessage("All"),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Already have an account?",
    ),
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
    "confirmPassword": MessageLookupByLibrary.simpleMessage("Confirm password"),
    "createAccount": MessageLookupByLibrary.simpleMessage("Create account"),
    "estimatedTotal": m6,
    "favorites": MessageLookupByLibrary.simpleMessage("Favorites"),
    "fullName": MessageLookupByLibrary.simpleMessage("Full name"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "home": MessageLookupByLibrary.simpleMessage("Home"),
    "invalidCredentials": MessageLookupByLibrary.simpleMessage(
      "The phone number/username or password is incorrect.",
    ),
    "loginButton": MessageLookupByLibrary.simpleMessage("Log in"),
    "loginFailed": MessageLookupByLibrary.simpleMessage(
      "Could not log in. Please try again.",
    ),
    "loginIdentifier": MessageLookupByLibrary.simpleMessage(
      "Phone number or username",
    ),
    "loginSubtitle": MessageLookupByLibrary.simpleMessage(
      "Log in to continue to the library.",
    ),
    "loginTitle": MessageLookupByLibrary.simpleMessage("Welcome back"),
    "logoutButton": MessageLookupByLibrary.simpleMessage("Sign out"),
    "networkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Check your connection and server address.",
    ),
    "noAccount": MessageLookupByLibrary.simpleMessage(
      "Don\'t have an account?",
    ),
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
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordTooShort": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 8 characters.",
    ),
    "passwordsDoNotMatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match.",
    ),
    "phoneInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter exactly 10 digits.",
    ),
    "phoneNumber": MessageLookupByLibrary.simpleMessage("Phone number"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "registerButton": MessageLookupByLibrary.simpleMessage("Create account"),
    "registerSubtitle": MessageLookupByLibrary.simpleMessage(
      "Enter your details to join the library.",
    ),
    "registerTitle": MessageLookupByLibrary.simpleMessage(
      "Create your account",
    ),
    "registrationFailed": MessageLookupByLibrary.simpleMessage(
      "Could not create your account. Check your details and try again.",
    ),
    "removeFromCart": MessageLookupByLibrary.simpleMessage("Remove from cart"),
    "removeFromFavorites": MessageLookupByLibrary.simpleMessage(
      "Remove from favorites",
    ),
    "requiredField": MessageLookupByLibrary.simpleMessage(
      "This field is required.",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "searchBooks": MessageLookupByLibrary.simpleMessage("Search books"),
    "serverError": MessageLookupByLibrary.simpleMessage(
      "The server is temporarily unavailable. Please try again.",
    ),
    "sessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your session has expired. Sign in again to continue.",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("Show password"),
    "switchToArabic": MessageLookupByLibrary.simpleMessage("العربية"),
    "switchToEnglish": MessageLookupByLibrary.simpleMessage("English"),
    "timeoutError": MessageLookupByLibrary.simpleMessage(
      "The request timed out. Please try again.",
    ),
    "unexpectedError": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Please try again.",
    ),
    "username": MessageLookupByLibrary.simpleMessage("Username"),
    "usernameHelp": MessageLookupByLibrary.simpleMessage(
      "A unique sign-in name: 3–30 lowercase English letters, numbers, or underscores.",
    ),
    "usernameInvalid": MessageLookupByLibrary.simpleMessage(
      "Use 3–30 lowercase English letters, numbers, or underscores.",
    ),
    "viewAll": MessageLookupByLibrary.simpleMessage("View all"),
    "walletBalance": MessageLookupByLibrary.simpleMessage("Wallet balance"),
    "welcomeAdmin": m7,
  };
}
