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

  static String m1(author) => "Author: ${author}";

  static String m2(count) => "${count} borrows";

  static String m3(id) => "Are you sure you want to cancel order #${id}?";

  static String m4(count) => "Selected: ${count} / 3";

  static String m5(count) => "${count}/3 selected";

  static String m6(count) => "${count} days";

  static String m7(bookTitle) =>
      "Delete \"${bookTitle}\" by setting its copy counts to zero? Books with borrowed copies cannot be deleted.";

  static String m8(count) => "Done (${count})";

  static String m9(amount) => "SYP ${amount}";

  static String m10(id) => "Mark order #${id} as received?";

  static String m11(id) =>
      "Mark order #${id} as returned and make its copies available again?";

  static String m12(id) => "Order #${id}";

  static String m13(current, last) => "Page ${current} of ${last}";

  static String m14(id) =>
      "Send order #${id}? The borrower\'s wallet will be charged and the copies will be reserved.";

  static String m15(count) => "Total books: ${count}";

  static String m16(count) => "Total users: ${count}";

  static String m17(count) => "${count} users per page";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addCategory": MessageLookupByLibrary.simpleMessage("Add"),
    "addEditBook": MessageLookupByLibrary.simpleMessage("Add / Edit Book"),
    "addFunds": MessageLookupByLibrary.simpleMessage("Add funds"),
    "addNewBook": MessageLookupByLibrary.simpleMessage("Add New Book"),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "adminAccessDenied": MessageLookupByLibrary.simpleMessage(
      "This account does not have administrator access.",
    ),
    "adminAppTitle": MessageLookupByLibrary.simpleMessage("Library Admin"),
    "adminLoginSubtitle": MessageLookupByLibrary.simpleMessage(
      "Sign in to manage the library dashboard.",
    ),
    "adminLoginTitle": MessageLookupByLibrary.simpleMessage(
      "Administrator sign in",
    ),
    "all": MessageLookupByLibrary.simpleMessage("All"),
    "availableCopies": m0,
    "bookAuthor": m1,
    "bookAuthorNameEnglish": MessageLookupByLibrary.simpleMessage(
      "Author (English only)",
    ),
    "bookCategoriesHint": MessageLookupByLibrary.simpleMessage(
      "Choose up to 3 categories. Selected categories appear below.",
    ),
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
    "bookTitleAr": MessageLookupByLibrary.simpleMessage("Book title in Arabic"),
    "bookTitleEn": MessageLookupByLibrary.simpleMessage(
      "Book title in English",
    ),
    "bookUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Could not update the book. Check the details and try again.",
    ),
    "bookUpdated": MessageLookupByLibrary.simpleMessage(
      "Book updated successfully.",
    ),
    "bookValidationFailed": MessageLookupByLibrary.simpleMessage(
      "Check the entered book details.",
    ),
    "books": MessageLookupByLibrary.simpleMessage("Books"),
    "booksLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load books. Please try again.",
    ),
    "booksTitle": MessageLookupByLibrary.simpleMessage("Books Catalog"),
    "borrowDuration": MessageLookupByLibrary.simpleMessage("duration"),
    "borrowRequests": MessageLookupByLibrary.simpleMessage("Borrow Requests"),
    "borrowStatisticsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load borrowing statistics.",
    ),
    "borrowedBooksThisMonth": MessageLookupByLibrary.simpleMessage(
      "Total books borrowed this month",
    ),
    "borrowedCount": m2,
    "borrower": MessageLookupByLibrary.simpleMessage("Borrower"),
    "borrowingDate": MessageLookupByLibrary.simpleMessage("Borrow date"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelOrderAction": MessageLookupByLibrary.simpleMessage("Cancel order"),
    "cancelOrderConfirmation": m3,
    "cancelOrderTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel this request?",
    ),
    "canceled": MessageLookupByLibrary.simpleMessage("Canceled"),
    "catalogManagement": MessageLookupByLibrary.simpleMessage(
      "Catalog Management",
    ),
    "categoriesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load categories.",
    ),
    "categoryDialogSelectedCount": m4,
    "categoryFieldSelectedCount": m5,
    "chooseCoverImage": MessageLookupByLibrary.simpleMessage(
      "Choose cover image",
    ),
    "chooseUserPrompt": MessageLookupByLibrary.simpleMessage(
      "Select a user to view their borrowing history.",
    ),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "copiesChangeLabel": MessageLookupByLibrary.simpleMessage(
      "Copies change (+/-)",
    ),
    "copyReductionFailed": MessageLookupByLibrary.simpleMessage(
      "Cannot reduce copies below the number currently borrowed.",
    ),
    "coverImageTitle": MessageLookupByLibrary.simpleMessage("Book cover image"),
    "coverImageUploadHint": MessageLookupByLibrary.simpleMessage(
      "Choose a cover image from your device",
    ),
    "createBook": MessageLookupByLibrary.simpleMessage("Save book"),
    "creatingBook": MessageLookupByLibrary.simpleMessage("Saving book..."),
    "currentlyBorrowedBooks": MessageLookupByLibrary.simpleMessage(
      "Currently borrowed books",
    ),
    "daysCount": m6,
    "decreaseCopies": MessageLookupByLibrary.simpleMessage(
      "Decrease number of copies",
    ),
    "deleteBookAction": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteBookConfirmation": m7,
    "deleteBookTitle": MessageLookupByLibrary.simpleMessage("Delete book?"),
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "doneSelectingCategories": m8,
    "dueDate": MessageLookupByLibrary.simpleMessage("Due date"),
    "editBook": MessageLookupByLibrary.simpleMessage("Edit Book"),
    "emptyBooks": MessageLookupByLibrary.simpleMessage(
      "There are no books to show.",
    ),
    "fees": MessageLookupByLibrary.simpleMessage("Fees"),
    "formattedBalance": m9,
    "fromDate": MessageLookupByLibrary.simpleMessage("From"),
    "generalNotification": MessageLookupByLibrary.simpleMessage("Notification"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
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
    "loadingBorrowStatistics": MessageLookupByLibrary.simpleMessage(
      "Loading borrowing statistics...",
    ),
    "loadingOrders": MessageLookupByLibrary.simpleMessage(
      "Loading borrow requests...",
    ),
    "loadingUsers": MessageLookupByLibrary.simpleMessage("Loading users..."),
    "loginButton": MessageLookupByLibrary.simpleMessage("Log in"),
    "loginFailed": MessageLookupByLibrary.simpleMessage(
      "Could not log in. Please try again.",
    ),
    "loginIdentifier": MessageLookupByLibrary.simpleMessage(
      "Phone number or username",
    ),
    "logoutButton": MessageLookupByLibrary.simpleMessage("Sign out"),
    "markAllNotificationsRead": MessageLookupByLibrary.simpleMessage(
      "Mark all as read",
    ),
    "markNotificationRead": MessageLookupByLibrary.simpleMessage(
      "Mark as read",
    ),
    "markReceived": MessageLookupByLibrary.simpleMessage("Mark as received"),
    "markReceivedConfirmation": m10,
    "markReceivedTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm receipt?",
    ),
    "markReturned": MessageLookupByLibrary.simpleMessage("Mark as returned"),
    "markReturnedConfirmation": m11,
    "markReturnedTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm return?",
    ),
    "networkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Check your connection and server address.",
    ),
    "newBorrowRequest": MessageLookupByLibrary.simpleMessage(
      "New borrowing request",
    ),
    "nextPage": MessageLookupByLibrary.simpleMessage("Next page"),
    "noBooksMatchSearch": MessageLookupByLibrary.simpleMessage(
      "No books match your search.",
    ),
    "noBorrowedBooksThisMonth": MessageLookupByLibrary.simpleMessage(
      "There are no borrowing records this month.",
    ),
    "noCategoriesAvailable": MessageLookupByLibrary.simpleMessage(
      "There are no categories available.",
    ),
    "noMatchingCategories": MessageLookupByLibrary.simpleMessage(
      "No matching categories.",
    ),
    "noNotifications": MessageLookupByLibrary.simpleMessage(
      "There are no notifications to show.",
    ),
    "noOrdersToShow": MessageLookupByLibrary.simpleMessage(
      "There are no requests to show.",
    ),
    "noUserOrders": MessageLookupByLibrary.simpleMessage(
      "This user has no borrow requests.",
    ),
    "noUsers": MessageLookupByLibrary.simpleMessage(
      "There are no users to show.",
    ),
    "noUsersMatchSearch": MessageLookupByLibrary.simpleMessage(
      "No users match your search.",
    ),
    "notAvailable": MessageLookupByLibrary.simpleMessage("Not available"),
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "notificationsAddedLater": MessageLookupByLibrary.simpleMessage(
      "Notifications will be added later.",
    ),
    "notificationsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load notifications. Please try again.",
    ),
    "notificationsMarkedRead": MessageLookupByLibrary.simpleMessage(
      "Notifications marked as read.",
    ),
    "operations": MessageLookupByLibrary.simpleMessage("Actions"),
    "orderCanceled": MessageLookupByLibrary.simpleMessage(
      "Request canceled successfully.",
    ),
    "orderMarkedReceived": MessageLookupByLibrary.simpleMessage(
      "Request marked as received.",
    ),
    "orderMarkedReturned": MessageLookupByLibrary.simpleMessage(
      "Request marked as returned.",
    ),
    "orderNumber": m12,
    "orderSent": MessageLookupByLibrary.simpleMessage(
      "Request sent successfully.",
    ),
    "orderUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Could not update this request. Please try again.",
    ),
    "ordersLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load borrow requests. Please try again.",
    ),
    "outOfStock": MessageLookupByLibrary.simpleMessage("Out of Stock"),
    "pageAddedLater": MessageLookupByLibrary.simpleMessage(
      "This page will be added in a later step.",
    ),
    "pageIndicator": m13,
    "paid": MessageLookupByLibrary.simpleMessage("Paid"),
    "partially_paid": MessageLookupByLibrary.simpleMessage("Partially paid"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "paymentStatus": MessageLookupByLibrary.simpleMessage("Payment status"),
    "phoneNumber": MessageLookupByLibrary.simpleMessage("Phone number"),
    "preparing": MessageLookupByLibrary.simpleMessage("Preparing"),
    "previousPage": MessageLookupByLibrary.simpleMessage("Previous page"),
    "readNotification": MessageLookupByLibrary.simpleMessage("Read"),
    "received": MessageLookupByLibrary.simpleMessage("Received"),
    "remainingAmount": MessageLookupByLibrary.simpleMessage("Remaining amount"),
    "removeCoverImage": MessageLookupByLibrary.simpleMessage(
      "Remove cover image",
    ),
    "rentPriceLabel": MessageLookupByLibrary.simpleMessage("Rental fee"),
    "rentPricePerDayLabel": MessageLookupByLibrary.simpleMessage("Rental fee "),
    "requestColumn": MessageLookupByLibrary.simpleMessage("Request"),
    "requestStatus": MessageLookupByLibrary.simpleMessage("Request status"),
    "requiredField": MessageLookupByLibrary.simpleMessage(
      "This field is required.",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "returnDate": MessageLookupByLibrary.simpleMessage("Return date"),
    "returned": MessageLookupByLibrary.simpleMessage("Returned"),
    "searchBooks": MessageLookupByLibrary.simpleMessage("Search books"),
    "searchCategories": MessageLookupByLibrary.simpleMessage(
      "Search categories",
    ),
    "searchUsers": MessageLookupByLibrary.simpleMessage(
      "Search users by name...",
    ),
    "selectBookCategory": MessageLookupByLibrary.simpleMessage(
      "Choose at least one category.",
    ),
    "selectUser": MessageLookupByLibrary.simpleMessage("Select user"),
    "send": MessageLookupByLibrary.simpleMessage("Send"),
    "sendOrderConfirmation": m14,
    "sendOrderTitle": MessageLookupByLibrary.simpleMessage(
      "Send this request?",
    ),
    "sent": MessageLookupByLibrary.simpleMessage("Sent"),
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
    "toDate": MessageLookupByLibrary.simpleMessage("To"),
    "topBorrowedBooksThisMonth": MessageLookupByLibrary.simpleMessage(
      "Most borrowed books this month",
    ),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalBooks": m15,
    "totalCopiesLabel": MessageLookupByLibrary.simpleMessage(
      "Number of copies",
    ),
    "totalUsers": m16,
    "undefinedAddress": MessageLookupByLibrary.simpleMessage("Not specified"),
    "unknownBook": MessageLookupByLibrary.simpleMessage("Unknown book"),
    "unpaid": MessageLookupByLibrary.simpleMessage("Unpaid"),
    "unreadNotification": MessageLookupByLibrary.simpleMessage("Unread"),
    "updateBook": MessageLookupByLibrary.simpleMessage("Update book"),
    "updatingBook": MessageLookupByLibrary.simpleMessage("Updating book..."),
    "userActivityReport": MessageLookupByLibrary.simpleMessage(
      "User Activity Report",
    ),
    "userBorrowHistory": MessageLookupByLibrary.simpleMessage(
      "Borrowing history",
    ),
    "userName": MessageLookupByLibrary.simpleMessage("User name"),
    "usersAndWallets": MessageLookupByLibrary.simpleMessage("Users & Wallets"),
    "usersLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load users. Please try again.",
    ),
    "usersOnPage": m17,
    "walletBalance": MessageLookupByLibrary.simpleMessage("Wallet balance"),
    "walletFundAmount": MessageLookupByLibrary.simpleMessage("Amount"),
    "walletFundFailed": MessageLookupByLibrary.simpleMessage(
      "Could not add funds. Check the amount and try again.",
    ),
    "walletFundInvalidAmount": MessageLookupByLibrary.simpleMessage(
      "Enter a positive amount with up to two decimal places.",
    ),
    "walletFundSuccess": MessageLookupByLibrary.simpleMessage(
      "Wallet funded successfully.",
    ),
    "walletFundTitle": MessageLookupByLibrary.simpleMessage(
      "Add funds to wallet",
    ),
  };
}
