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

  static String m6(bookTitle) =>
      "Delete \"${bookTitle}\" by setting its copy counts to zero? Books with borrowed copies cannot be deleted.";

  static String m7(total) => "Estimated total: ${total}";

  static String m8(current, last) => "Page ${current} of ${last}";

  static String m9(count) => "Total books: ${count}";

  static String m10(name) => "Welcome, ${name}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addEditBook": MessageLookupByLibrary.simpleMessage("Add / Edit Book"),
    "addNewBook": MessageLookupByLibrary.simpleMessage("Add New Book"),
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
    "bookAuthorName": MessageLookupByLibrary.simpleMessage("Author name"),
    "bookAuthorNameEnglish": MessageLookupByLibrary.simpleMessage(
      "Author (English only)",
    ),
    "bookCategoriesHint": MessageLookupByLibrary.simpleMessage(
      "Choose one category. It will be shared by both language labels.",
    ),
    "bookCategory": m3,
    "bookCategoryLabel": MessageLookupByLibrary.simpleMessage("Book category"),
    "bookCreateFailed": MessageLookupByLibrary.simpleMessage(
      "Could not add the book. Check the details and try again.",
    ),
    "bookCreated": MessageLookupByLibrary.simpleMessage(
      "Book added successfully.",
    ),
    "bookDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Could not delete the book. Please try again.",
    ),
    "bookDeleteHasBorrowedCopies": MessageLookupByLibrary.simpleMessage(
      "This book cannot be deleted while copies are borrowed.",
    ),
    "bookDeleted": MessageLookupByLibrary.simpleMessage(
      "Book copy counts were set to zero.",
    ),
    "bookDescriptionAr": MessageLookupByLibrary.simpleMessage(
      "Book description in Arabic",
    ),
    "bookDescriptionEn": MessageLookupByLibrary.simpleMessage(
      "Book description in English",
    ),
    "bookDetailsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load this book. Please try again.",
    ),
    "bookRentalFee": m4,
    "bookTitleAr": MessageLookupByLibrary.simpleMessage("Book title in Arabic"),
    "bookTitleEn": MessageLookupByLibrary.simpleMessage(
      "Book title in English",
    ),
    "bookUnavailable": MessageLookupByLibrary.simpleMessage("Unavailable"),
    "bookUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Could not update the book. Check the details and try again.",
    ),
    "bookUpdated": MessageLookupByLibrary.simpleMessage(
      "Book updated successfully.",
    ),
    "bookValidationFailed": MessageLookupByLibrary.simpleMessage(
      "Check the entered book details.",
    ),
    "booksLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load books. Please try again.",
    ),
    "booksSubtitle": MessageLookupByLibrary.simpleMessage(
      "Browse the books in the library.",
    ),
    "booksTitle": MessageLookupByLibrary.simpleMessage("Books Catalog"),
    "borrowRequests": MessageLookupByLibrary.simpleMessage("Borrow Requests"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cart": MessageLookupByLibrary.simpleMessage("Cart"),
    "cartEmpty": MessageLookupByLibrary.simpleMessage("Your cart is empty."),
    "catalogManagement": MessageLookupByLibrary.simpleMessage(
      "Catalog Management",
    ),
    "categoriesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load categories.",
    ),
    "categoryArabic": MessageLookupByLibrary.simpleMessage("Category (Arabic)"),
    "categoryBooksAddedLater": m5,
    "categoryEnglish": MessageLookupByLibrary.simpleMessage(
      "Category (English)",
    ),
    "categoryFiction": MessageLookupByLibrary.simpleMessage("Fiction"),
    "categoryHistory": MessageLookupByLibrary.simpleMessage("History"),
    "categoryLiterature": MessageLookupByLibrary.simpleMessage("Literature"),
    "categoryScience": MessageLookupByLibrary.simpleMessage("Science"),
    "chooseCoverImage": MessageLookupByLibrary.simpleMessage(
      "Choose cover image",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("Confirm password"),
    "copiesChangeLabel": MessageLookupByLibrary.simpleMessage(
      "Copies change (+/-)",
    ),
    "copyReductionFailed": MessageLookupByLibrary.simpleMessage(
      "Cannot reduce copies below the number currently borrowed.",
    ),
    "coverImageOptional": MessageLookupByLibrary.simpleMessage(
      "Cover image (optional)",
    ),
    "coverImageTitle": MessageLookupByLibrary.simpleMessage("Book cover image"),
    "coverImageUploadHint": MessageLookupByLibrary.simpleMessage(
      "Choose a cover image from your device",
    ),
    "createAccount": MessageLookupByLibrary.simpleMessage("Create account"),
    "createBook": MessageLookupByLibrary.simpleMessage("Save book"),
    "creatingBook": MessageLookupByLibrary.simpleMessage("Saving book..."),
    "decreaseCopies": MessageLookupByLibrary.simpleMessage(
      "Decrease number of copies",
    ),
    "deleteBookAction": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteBookConfirmation": m6,
    "deleteBookTitle": MessageLookupByLibrary.simpleMessage("Delete book?"),
    "editBook": MessageLookupByLibrary.simpleMessage("Edit Book"),
    "emptyBooks": MessageLookupByLibrary.simpleMessage(
      "There are no books to show.",
    ),
    "estimatedTotal": m7,
    "favorites": MessageLookupByLibrary.simpleMessage("Favorites"),
    "fullName": MessageLookupByLibrary.simpleMessage("Full name"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "home": MessageLookupByLibrary.simpleMessage("Home"),
    "imageReadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not read the selected image.",
    ),
    "imageTooLarge": MessageLookupByLibrary.simpleMessage(
      "The image must not exceed 2 MB.",
    ),
    "increaseCopies": MessageLookupByLibrary.simpleMessage(
      "Increase number of copies",
    ),
    "invalidCopies": MessageLookupByLibrary.simpleMessage(
      "Enter a whole number greater than zero.",
    ),
    "invalidCopiesChange": MessageLookupByLibrary.simpleMessage(
      "Enter a whole number.",
    ),
    "invalidCredentials": MessageLookupByLibrary.simpleMessage(
      "The phone number/username or password is incorrect.",
    ),
    "invalidRentPrice": MessageLookupByLibrary.simpleMessage(
      "Enter a valid, non-negative rental fee.",
    ),
    "loadingBooks": MessageLookupByLibrary.simpleMessage("Loading books..."),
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
    "nextPage": MessageLookupByLibrary.simpleMessage("Next page"),
    "noAccount": MessageLookupByLibrary.simpleMessage(
      "Don\'t have an account?",
    ),
    "noBooksMatchSearch": MessageLookupByLibrary.simpleMessage(
      "No books match your search.",
    ),
    "noCategoriesAvailable": MessageLookupByLibrary.simpleMessage(
      "There are no categories available.",
    ),
    "noMatchingCategories": MessageLookupByLibrary.simpleMessage(
      "No matching categories.",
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
    "outOfStock": MessageLookupByLibrary.simpleMessage("Out of Stock"),
    "pageAddedLater": MessageLookupByLibrary.simpleMessage(
      "This page will be added in a later step.",
    ),
    "pageIndicator": m8,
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
    "previousPage": MessageLookupByLibrary.simpleMessage("Previous page"),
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
    "removeCoverImage": MessageLookupByLibrary.simpleMessage(
      "Remove cover image",
    ),
    "removeFromCart": MessageLookupByLibrary.simpleMessage("Remove from cart"),
    "removeFromFavorites": MessageLookupByLibrary.simpleMessage(
      "Remove from favorites",
    ),
    "rentPriceLabel": MessageLookupByLibrary.simpleMessage("Rental fee"),
    "rentPricePerDayLabel": MessageLookupByLibrary.simpleMessage(
      "Rental fee (per day)",
    ),
    "requiredField": MessageLookupByLibrary.simpleMessage(
      "This field is required.",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "searchBooks": MessageLookupByLibrary.simpleMessage("Search books"),
    "searchCategories": MessageLookupByLibrary.simpleMessage(
      "Search categories",
    ),
    "selectBookCategory": MessageLookupByLibrary.simpleMessage(
      "Choose one category.",
    ),
    "selectCategory": MessageLookupByLibrary.simpleMessage("Choose a category"),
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
    "totalBooks": m9,
    "totalCopiesLabel": MessageLookupByLibrary.simpleMessage(
      "Number of copies",
    ),
    "unexpectedError": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Please try again.",
    ),
    "updateBook": MessageLookupByLibrary.simpleMessage("Update book"),
    "updatingBook": MessageLookupByLibrary.simpleMessage("Updating book..."),
    "userActivityReport": MessageLookupByLibrary.simpleMessage(
      "User Activity Report",
    ),
    "username": MessageLookupByLibrary.simpleMessage("Username"),
    "usernameHelp": MessageLookupByLibrary.simpleMessage(
      "A unique sign-in name: 3–30 lowercase English letters, numbers, or underscores.",
    ),
    "usernameInvalid": MessageLookupByLibrary.simpleMessage(
      "Use 3–30 lowercase English letters, numbers, or underscores.",
    ),
    "usersAndWallets": MessageLookupByLibrary.simpleMessage("Users & Wallets"),
    "viewAll": MessageLookupByLibrary.simpleMessage("View all"),
    "walletBalance": MessageLookupByLibrary.simpleMessage("Wallet balance"),
    "welcomeAdmin": m10,
  };
}
