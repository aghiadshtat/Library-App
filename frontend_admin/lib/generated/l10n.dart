// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Library Admin`
  String get adminAppTitle {
    return Intl.message(
      'Library Admin',
      name: 'adminAppTitle',
      desc: '',
      args: [],
    );
  }

  /// `Administrator sign in`
  String get adminLoginTitle {
    return Intl.message(
      'Administrator sign in',
      name: 'adminLoginTitle',
      desc: '',
      args: [],
    );
  }

  /// `Sign in to manage the library dashboard.`
  String get adminLoginSubtitle {
    return Intl.message(
      'Sign in to manage the library dashboard.',
      name: 'adminLoginSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `This account does not have administrator access.`
  String get adminAccessDenied {
    return Intl.message(
      'This account does not have administrator access.',
      name: 'adminAccessDenied',
      desc: '',
      args: [],
    );
  }

  /// `Your session has expired. Sign in again to continue.`
  String get sessionExpired {
    return Intl.message(
      'Your session has expired. Sign in again to continue.',
      name: 'sessionExpired',
      desc: '',
      args: [],
    );
  }

  /// `Books Catalog`
  String get booksTitle {
    return Intl.message(
      'Books Catalog',
      name: 'booksTitle',
      desc: '',
      args: [],
    );
  }

  /// `Catalog Management`
  String get catalogManagement {
    return Intl.message(
      'Catalog Management',
      name: 'catalogManagement',
      desc: '',
      args: [],
    );
  }

  /// `Total books: {count}`
  String totalBooks(Object count) {
    return Intl.message(
      'Total books: $count',
      name: 'totalBooks',
      desc: '',
      args: [count],
    );
  }

  /// `Add / Edit Book`
  String get addEditBook {
    return Intl.message(
      'Add / Edit Book',
      name: 'addEditBook',
      desc: '',
      args: [],
    );
  }

  /// `Borrow Requests`
  String get borrowRequests {
    return Intl.message(
      'Borrow Requests',
      name: 'borrowRequests',
      desc: '',
      args: [],
    );
  }

  /// `User Activity Report`
  String get userActivityReport {
    return Intl.message(
      'User Activity Report',
      name: 'userActivityReport',
      desc: '',
      args: [],
    );
  }

  /// `Users & Wallets`
  String get usersAndWallets {
    return Intl.message(
      'Users & Wallets',
      name: 'usersAndWallets',
      desc: '',
      args: [],
    );
  }

  /// `User name`
  String get userName {
    return Intl.message('User name', name: 'userName', desc: '', args: []);
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `Actions`
  String get operations {
    return Intl.message('Actions', name: 'operations', desc: '', args: []);
  }

  /// `Add funds`
  String get addFunds {
    return Intl.message('Add funds', name: 'addFunds', desc: '', args: []);
  }

  /// `Search users by name...`
  String get searchUsers {
    return Intl.message(
      'Search users by name...',
      name: 'searchUsers',
      desc: '',
      args: [],
    );
  }

  /// `Loading users...`
  String get loadingUsers {
    return Intl.message(
      'Loading users...',
      name: 'loadingUsers',
      desc: '',
      args: [],
    );
  }

  /// `Could not load users. Please try again.`
  String get usersLoadFailed {
    return Intl.message(
      'Could not load users. Please try again.',
      name: 'usersLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `There are no users to show.`
  String get noUsers {
    return Intl.message(
      'There are no users to show.',
      name: 'noUsers',
      desc: '',
      args: [],
    );
  }

  /// `No users match your search.`
  String get noUsersMatchSearch {
    return Intl.message(
      'No users match your search.',
      name: 'noUsersMatchSearch',
      desc: '',
      args: [],
    );
  }

  /// `Not specified`
  String get undefinedAddress {
    return Intl.message(
      'Not specified',
      name: 'undefinedAddress',
      desc: '',
      args: [],
    );
  }

  /// `Add funds to wallet`
  String get walletFundTitle {
    return Intl.message(
      'Add funds to wallet',
      name: 'walletFundTitle',
      desc: '',
      args: [],
    );
  }

  /// `Amount`
  String get walletFundAmount {
    return Intl.message('Amount', name: 'walletFundAmount', desc: '', args: []);
  }

  /// `Enter a positive amount with up to two decimal places.`
  String get walletFundInvalidAmount {
    return Intl.message(
      'Enter a positive amount with up to two decimal places.',
      name: 'walletFundInvalidAmount',
      desc: '',
      args: [],
    );
  }

  /// `Wallet funded successfully.`
  String get walletFundSuccess {
    return Intl.message(
      'Wallet funded successfully.',
      name: 'walletFundSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Could not add funds. Check the amount and try again.`
  String get walletFundFailed {
    return Intl.message(
      'Could not add funds. Check the amount and try again.',
      name: 'walletFundFailed',
      desc: '',
      args: [],
    );
  }

  /// `Total users: {count}`
  String totalUsers(Object count) {
    return Intl.message(
      'Total users: $count',
      name: 'totalUsers',
      desc: '',
      args: [count],
    );
  }

  /// `{count} users per page`
  String usersOnPage(Object count) {
    return Intl.message(
      '$count users per page',
      name: 'usersOnPage',
      desc: '',
      args: [count],
    );
  }

  /// `SYP {amount}`
  String formattedBalance(Object amount) {
    return Intl.message(
      'SYP $amount',
      name: 'formattedBalance',
      desc: '',
      args: [amount],
    );
  }

  /// `Add New Book`
  String get addNewBook {
    return Intl.message('Add New Book', name: 'addNewBook', desc: '', args: []);
  }

  /// `Edit Book`
  String get editBook {
    return Intl.message('Edit Book', name: 'editBook', desc: '', args: []);
  }

  /// `Book title in English`
  String get bookTitleEn {
    return Intl.message(
      'Book title in English',
      name: 'bookTitleEn',
      desc: '',
      args: [],
    );
  }

  /// `Book title in Arabic`
  String get bookTitleAr {
    return Intl.message(
      'Book title in Arabic',
      name: 'bookTitleAr',
      desc: '',
      args: [],
    );
  }

  /// `Author (English only)`
  String get bookAuthorNameEnglish {
    return Intl.message(
      'Author (English only)',
      name: 'bookAuthorNameEnglish',
      desc: '',
      args: [],
    );
  }

  /// `Book description in English`
  String get bookDescriptionEn {
    return Intl.message(
      'Book description in English',
      name: 'bookDescriptionEn',
      desc: '',
      args: [],
    );
  }

  /// `Book description in Arabic`
  String get bookDescriptionAr {
    return Intl.message(
      'Book description in Arabic',
      name: 'bookDescriptionAr',
      desc: '',
      args: [],
    );
  }

  /// `Number of copies`
  String get totalCopiesLabel {
    return Intl.message(
      'Number of copies',
      name: 'totalCopiesLabel',
      desc: '',
      args: [],
    );
  }

  /// `Copies change (+/-)`
  String get copiesChangeLabel {
    return Intl.message(
      'Copies change (+/-)',
      name: 'copiesChangeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Rental fee`
  String get rentPriceLabel {
    return Intl.message(
      'Rental fee',
      name: 'rentPriceLabel',
      desc: '',
      args: [],
    );
  }

  /// `Rental fee `
  String get rentPricePerDayLabel {
    return Intl.message(
      'Rental fee ',
      name: 'rentPricePerDayLabel',
      desc: '',
      args: [],
    );
  }

  /// `Book category`
  String get bookCategoryLabel {
    return Intl.message(
      'Book category',
      name: 'bookCategoryLabel',
      desc: '',
      args: [],
    );
  }

  /// `Choose up to 3 categories. Selected categories appear below.`
  String get bookCategoriesHint {
    return Intl.message(
      'Choose up to 3 categories. Selected categories appear below.',
      name: 'bookCategoriesHint',
      desc: '',
      args: [],
    );
  }

  /// `There are no categories available.`
  String get noCategoriesAvailable {
    return Intl.message(
      'There are no categories available.',
      name: 'noCategoriesAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Search categories`
  String get searchCategories {
    return Intl.message(
      'Search categories',
      name: 'searchCategories',
      desc: '',
      args: [],
    );
  }

  /// `No matching categories.`
  String get noMatchingCategories {
    return Intl.message(
      'No matching categories.',
      name: 'noMatchingCategories',
      desc: '',
      args: [],
    );
  }

  /// `Add`
  String get addCategory {
    return Intl.message('Add', name: 'addCategory', desc: '', args: []);
  }

  /// `Selected: {count} / 3`
  String categoryDialogSelectedCount(int count) {
    return Intl.message(
      'Selected: $count / 3',
      name: 'categoryDialogSelectedCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count}/3 selected`
  String categoryFieldSelectedCount(int count) {
    return Intl.message(
      '$count/3 selected',
      name: 'categoryFieldSelectedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Done ({count})`
  String doneSelectingCategories(int count) {
    return Intl.message(
      'Done ($count)',
      name: 'doneSelectingCategories',
      desc: '',
      args: [count],
    );
  }

  /// `Could not load categories.`
  String get categoriesLoadFailed {
    return Intl.message(
      'Could not load categories.',
      name: 'categoriesLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Choose at least one category.`
  String get selectBookCategory {
    return Intl.message(
      'Choose at least one category.',
      name: 'selectBookCategory',
      desc: '',
      args: [],
    );
  }

  /// `Enter a whole number greater than zero.`
  String get invalidCopies {
    return Intl.message(
      'Enter a whole number greater than zero.',
      name: 'invalidCopies',
      desc: '',
      args: [],
    );
  }

  /// `Enter a whole number.`
  String get invalidCopiesChange {
    return Intl.message(
      'Enter a whole number.',
      name: 'invalidCopiesChange',
      desc: '',
      args: [],
    );
  }

  /// `Cannot reduce copies below the number currently borrowed.`
  String get copyReductionFailed {
    return Intl.message(
      'Cannot reduce copies below the number currently borrowed.',
      name: 'copyReductionFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not load this book. Please try again.`
  String get bookDetailsLoadFailed {
    return Intl.message(
      'Could not load this book. Please try again.',
      name: 'bookDetailsLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid, non-negative rental fee.`
  String get invalidRentPrice {
    return Intl.message(
      'Enter a valid, non-negative rental fee.',
      name: 'invalidRentPrice',
      desc: '',
      args: [],
    );
  }

  /// `Book cover image`
  String get coverImageTitle {
    return Intl.message(
      'Book cover image',
      name: 'coverImageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose a cover image from your device`
  String get coverImageUploadHint {
    return Intl.message(
      'Choose a cover image from your device',
      name: 'coverImageUploadHint',
      desc: '',
      args: [],
    );
  }

  /// `Choose cover image`
  String get chooseCoverImage {
    return Intl.message(
      'Choose cover image',
      name: 'chooseCoverImage',
      desc: '',
      args: [],
    );
  }

  /// `Remove cover image`
  String get removeCoverImage {
    return Intl.message(
      'Remove cover image',
      name: 'removeCoverImage',
      desc: '',
      args: [],
    );
  }

  /// `Increase number of copies`
  String get increaseCopies {
    return Intl.message(
      'Increase number of copies',
      name: 'increaseCopies',
      desc: '',
      args: [],
    );
  }

  /// `Decrease number of copies`
  String get decreaseCopies {
    return Intl.message(
      'Decrease number of copies',
      name: 'decreaseCopies',
      desc: '',
      args: [],
    );
  }

  /// `The image must not exceed 2 MB.`
  String get imageTooLarge {
    return Intl.message(
      'The image must not exceed 2 MB.',
      name: 'imageTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Could not read the selected image.`
  String get imageReadFailed {
    return Intl.message(
      'Could not read the selected image.',
      name: 'imageReadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Save book`
  String get createBook {
    return Intl.message('Save book', name: 'createBook', desc: '', args: []);
  }

  /// `Saving book...`
  String get creatingBook {
    return Intl.message(
      'Saving book...',
      name: 'creatingBook',
      desc: '',
      args: [],
    );
  }

  /// `Book added successfully.`
  String get bookCreated {
    return Intl.message(
      'Book added successfully.',
      name: 'bookCreated',
      desc: '',
      args: [],
    );
  }

  /// `Could not add the book. Check the details and try again.`
  String get bookCreateFailed {
    return Intl.message(
      'Could not add the book. Check the details and try again.',
      name: 'bookCreateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Update book`
  String get updateBook {
    return Intl.message('Update book', name: 'updateBook', desc: '', args: []);
  }

  /// `Updating book...`
  String get updatingBook {
    return Intl.message(
      'Updating book...',
      name: 'updatingBook',
      desc: '',
      args: [],
    );
  }

  /// `Book updated successfully.`
  String get bookUpdated {
    return Intl.message(
      'Book updated successfully.',
      name: 'bookUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Could not update the book. Check the details and try again.`
  String get bookUpdateFailed {
    return Intl.message(
      'Could not update the book. Check the details and try again.',
      name: 'bookUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Delete book?`
  String get deleteBookTitle {
    return Intl.message(
      'Delete book?',
      name: 'deleteBookTitle',
      desc: '',
      args: [],
    );
  }

  /// `Delete "{bookTitle}" by setting its copy counts to zero? Books with borrowed copies cannot be deleted.`
  String deleteBookConfirmation(Object bookTitle) {
    return Intl.message(
      'Delete "$bookTitle" by setting its copy counts to zero? Books with borrowed copies cannot be deleted.',
      name: 'deleteBookConfirmation',
      desc: '',
      args: [bookTitle],
    );
  }

  /// `Delete`
  String get deleteBookAction {
    return Intl.message('Delete', name: 'deleteBookAction', desc: '', args: []);
  }

  /// `Book copy counts were set to zero.`
  String get bookDeleted {
    return Intl.message(
      'Book copy counts were set to zero.',
      name: 'bookDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Could not delete the book. Please try again.`
  String get bookDeleteFailed {
    return Intl.message(
      'Could not delete the book. Please try again.',
      name: 'bookDeleteFailed',
      desc: '',
      args: [],
    );
  }

  /// `This book cannot be deleted while copies are borrowed.`
  String get bookDeleteHasBorrowedCopies {
    return Intl.message(
      'This book cannot be deleted while copies are borrowed.',
      name: 'bookDeleteHasBorrowedCopies',
      desc: '',
      args: [],
    );
  }

  /// `Check the entered book details.`
  String get bookValidationFailed {
    return Intl.message(
      'Check the entered book details.',
      name: 'bookValidationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Out of Stock`
  String get outOfStock {
    return Intl.message('Out of Stock', name: 'outOfStock', desc: '', args: []);
  }

  /// `Loading books...`
  String get loadingBooks {
    return Intl.message(
      'Loading books...',
      name: 'loadingBooks',
      desc: '',
      args: [],
    );
  }

  /// `Could not load books. Please try again.`
  String get booksLoadFailed {
    return Intl.message(
      'Could not load books. Please try again.',
      name: 'booksLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `There are no books to show.`
  String get emptyBooks {
    return Intl.message(
      'There are no books to show.',
      name: 'emptyBooks',
      desc: '',
      args: [],
    );
  }

  /// `Previous page`
  String get previousPage {
    return Intl.message(
      'Previous page',
      name: 'previousPage',
      desc: '',
      args: [],
    );
  }

  /// `Next page`
  String get nextPage {
    return Intl.message('Next page', name: 'nextPage', desc: '', args: []);
  }

  /// `Page {current} of {last}`
  String pageIndicator(Object current, Object last) {
    return Intl.message(
      'Page $current of $last',
      name: 'pageIndicator',
      desc: '',
      args: [current, last],
    );
  }

  /// `Sign out`
  String get logoutButton {
    return Intl.message('Sign out', name: 'logoutButton', desc: '', args: []);
  }

  /// `العربية`
  String get switchToArabic {
    return Intl.message('العربية', name: 'switchToArabic', desc: '', args: []);
  }

  /// `English`
  String get switchToEnglish {
    return Intl.message('English', name: 'switchToEnglish', desc: '', args: []);
  }

  /// `Search books`
  String get searchBooks {
    return Intl.message(
      'Search books',
      name: 'searchBooks',
      desc: '',
      args: [],
    );
  }

  /// `Clear search`
  String get clearSearch {
    return Intl.message(
      'Clear search',
      name: 'clearSearch',
      desc: '',
      args: [],
    );
  }

  /// `Notifications`
  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
      desc: '',
      args: [],
    );
  }

  /// `There are no notifications to show.`
  String get noNotifications {
    return Intl.message(
      'There are no notifications to show.',
      name: 'noNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Could not load notifications. Please try again.`
  String get notificationsLoadFailed {
    return Intl.message(
      'Could not load notifications. Please try again.',
      name: 'notificationsLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Mark all as read`
  String get markAllNotificationsRead {
    return Intl.message(
      'Mark all as read',
      name: 'markAllNotificationsRead',
      desc: '',
      args: [],
    );
  }

  /// `Mark as read`
  String get markNotificationRead {
    return Intl.message(
      'Mark as read',
      name: 'markNotificationRead',
      desc: '',
      args: [],
    );
  }

  /// `Notifications marked as read.`
  String get notificationsMarkedRead {
    return Intl.message(
      'Notifications marked as read.',
      name: 'notificationsMarkedRead',
      desc: '',
      args: [],
    );
  }

  /// `New borrowing request`
  String get newBorrowRequest {
    return Intl.message(
      'New borrowing request',
      name: 'newBorrowRequest',
      desc: '',
      args: [],
    );
  }

  /// `Notification`
  String get generalNotification {
    return Intl.message(
      'Notification',
      name: 'generalNotification',
      desc: '',
      args: [],
    );
  }

  /// `Read`
  String get readNotification {
    return Intl.message('Read', name: 'readNotification', desc: '', args: []);
  }

  /// `Unread`
  String get unreadNotification {
    return Intl.message(
      'Unread',
      name: 'unreadNotification',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get all {
    return Intl.message('All', name: 'all', desc: '', args: []);
  }

  /// `Wallet balance`
  String get walletBalance {
    return Intl.message(
      'Wallet balance',
      name: 'walletBalance',
      desc: '',
      args: [],
    );
  }

  /// `No books match your search.`
  String get noBooksMatchSearch {
    return Intl.message(
      'No books match your search.',
      name: 'noBooksMatchSearch',
      desc: '',
      args: [],
    );
  }

  /// `This page will be added in a later step.`
  String get pageAddedLater {
    return Intl.message(
      'This page will be added in a later step.',
      name: 'pageAddedLater',
      desc: '',
      args: [],
    );
  }

  /// `Notifications will be added later.`
  String get notificationsAddedLater {
    return Intl.message(
      'Notifications will be added later.',
      name: 'notificationsAddedLater',
      desc: '',
      args: [],
    );
  }

  /// `Author: {author}`
  String bookAuthor(Object author) {
    return Intl.message(
      'Author: $author',
      name: 'bookAuthor',
      desc: '',
      args: [author],
    );
  }

  /// `Available copies: {count}`
  String availableCopies(Object count) {
    return Intl.message(
      'Available copies: $count',
      name: 'availableCopies',
      desc: '',
      args: [count],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `Phone number or username`
  String get loginIdentifier {
    return Intl.message(
      'Phone number or username',
      name: 'loginIdentifier',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Show password`
  String get showPassword {
    return Intl.message(
      'Show password',
      name: 'showPassword',
      desc: '',
      args: [],
    );
  }

  /// `Hide password`
  String get hidePassword {
    return Intl.message(
      'Hide password',
      name: 'hidePassword',
      desc: '',
      args: [],
    );
  }

  /// `Log in`
  String get loginButton {
    return Intl.message('Log in', name: 'loginButton', desc: '', args: []);
  }

  /// `Phone number`
  String get phoneNumber {
    return Intl.message(
      'Phone number',
      name: 'phoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `This field is required.`
  String get requiredField {
    return Intl.message(
      'This field is required.',
      name: 'requiredField',
      desc: '',
      args: [],
    );
  }

  /// `The phone number/username or password is incorrect.`
  String get invalidCredentials {
    return Intl.message(
      'The phone number/username or password is incorrect.',
      name: 'invalidCredentials',
      desc: '',
      args: [],
    );
  }

  /// `Could not log in. Please try again.`
  String get loginFailed {
    return Intl.message(
      'Could not log in. Please try again.',
      name: 'loginFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect. Check your connection and server address.`
  String get networkError {
    return Intl.message(
      'Could not connect. Check your connection and server address.',
      name: 'networkError',
      desc: '',
      args: [],
    );
  }

  /// `The request timed out. Please try again.`
  String get timeoutError {
    return Intl.message(
      'The request timed out. Please try again.',
      name: 'timeoutError',
      desc: '',
      args: [],
    );
  }

  /// `The server is temporarily unavailable. Please try again.`
  String get serverError {
    return Intl.message(
      'The server is temporarily unavailable. Please try again.',
      name: 'serverError',
      desc: '',
      args: [],
    );
  }

  /// `Currently borrowed books`
  String get currentlyBorrowedBooks {
    return Intl.message(
      'Currently borrowed books',
      name: 'currentlyBorrowedBooks',
      desc: '',
      args: [],
    );
  }

  /// `Total books borrowed this month`
  String get borrowedBooksThisMonth {
    return Intl.message(
      'Total books borrowed this month',
      name: 'borrowedBooksThisMonth',
      desc: '',
      args: [],
    );
  }

  /// `Most borrowed books this month`
  String get topBorrowedBooksThisMonth {
    return Intl.message(
      'Most borrowed books this month',
      name: 'topBorrowedBooksThisMonth',
      desc: '',
      args: [],
    );
  }

  /// `There are no borrowing records this month.`
  String get noBorrowedBooksThisMonth {
    return Intl.message(
      'There are no borrowing records this month.',
      name: 'noBorrowedBooksThisMonth',
      desc: '',
      args: [],
    );
  }

  /// `Loading borrowing statistics...`
  String get loadingBorrowStatistics {
    return Intl.message(
      'Loading borrowing statistics...',
      name: 'loadingBorrowStatistics',
      desc: '',
      args: [],
    );
  }

  /// `Could not load borrowing statistics.`
  String get borrowStatisticsLoadFailed {
    return Intl.message(
      'Could not load borrowing statistics.',
      name: 'borrowStatisticsLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `{count} borrows`
  String borrowedCount(Object count) {
    return Intl.message(
      '$count borrows',
      name: 'borrowedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Preparing`
  String get preparing {
    return Intl.message('Preparing', name: 'preparing', desc: '', args: []);
  }

  /// `Sent`
  String get sent {
    return Intl.message('Sent', name: 'sent', desc: '', args: []);
  }

  /// `Received`
  String get received {
    return Intl.message('Received', name: 'received', desc: '', args: []);
  }

  /// `Returned`
  String get returned {
    return Intl.message('Returned', name: 'returned', desc: '', args: []);
  }

  /// `Canceled`
  String get canceled {
    return Intl.message('Canceled', name: 'canceled', desc: '', args: []);
  }

  /// `From`
  String get fromDate {
    return Intl.message('From', name: 'fromDate', desc: '', args: []);
  }

  /// `To`
  String get toDate {
    return Intl.message('To', name: 'toDate', desc: '', args: []);
  }

  /// `Clear`
  String get clear {
    return Intl.message('Clear', name: 'clear', desc: '', args: []);
  }

  /// `Loading borrow requests...`
  String get loadingOrders {
    return Intl.message(
      'Loading borrow requests...',
      name: 'loadingOrders',
      desc: '',
      args: [],
    );
  }

  /// `There are no requests to show.`
  String get noOrdersToShow {
    return Intl.message(
      'There are no requests to show.',
      name: 'noOrdersToShow',
      desc: '',
      args: [],
    );
  }

  /// `Books`
  String get books {
    return Intl.message('Books', name: 'books', desc: '', args: []);
  }

  /// `Borrower`
  String get borrower {
    return Intl.message('Borrower', name: 'borrower', desc: '', args: []);
  }

  /// `Order #{id}`
  String orderNumber(Object id) {
    return Intl.message(
      'Order #$id',
      name: 'orderNumber',
      desc: '',
      args: [id],
    );
  }

  /// `Paid`
  String get paid {
    return Intl.message('Paid', name: 'paid', desc: '', args: []);
  }

  /// `Unpaid`
  String get unpaid {
    return Intl.message('Unpaid', name: 'unpaid', desc: '', args: []);
  }

  /// `Partially paid`
  String get partially_paid {
    return Intl.message(
      'Partially paid',
      name: 'partially_paid',
      desc: '',
      args: [],
    );
  }

  /// `Remaining amount`
  String get remainingAmount {
    return Intl.message(
      'Remaining amount',
      name: 'remainingAmount',
      desc: '',
      args: [],
    );
  }

  /// `duration`
  String get borrowDuration {
    return Intl.message('duration', name: 'borrowDuration', desc: '', args: []);
  }

  /// `Select user`
  String get selectUser {
    return Intl.message('Select user', name: 'selectUser', desc: '', args: []);
  }

  /// `Select a user to view their borrowing history.`
  String get chooseUserPrompt {
    return Intl.message(
      'Select a user to view their borrowing history.',
      name: 'chooseUserPrompt',
      desc: '',
      args: [],
    );
  }

  /// `Borrowing history`
  String get userBorrowHistory {
    return Intl.message(
      'Borrowing history',
      name: 'userBorrowHistory',
      desc: '',
      args: [],
    );
  }

  /// `This user has no borrow requests.`
  String get noUserOrders {
    return Intl.message(
      'This user has no borrow requests.',
      name: 'noUserOrders',
      desc: '',
      args: [],
    );
  }

  /// `Request`
  String get requestColumn {
    return Intl.message('Request', name: 'requestColumn', desc: '', args: []);
  }

  /// `Borrow date`
  String get borrowingDate {
    return Intl.message(
      'Borrow date',
      name: 'borrowingDate',
      desc: '',
      args: [],
    );
  }

  /// `Return date`
  String get returnDate {
    return Intl.message('Return date', name: 'returnDate', desc: '', args: []);
  }

  /// `Fees`
  String get fees {
    return Intl.message('Fees', name: 'fees', desc: '', args: []);
  }

  /// `Payment status`
  String get paymentStatus {
    return Intl.message(
      'Payment status',
      name: 'paymentStatus',
      desc: '',
      args: [],
    );
  }

  /// `Request status`
  String get requestStatus {
    return Intl.message(
      'Request status',
      name: 'requestStatus',
      desc: '',
      args: [],
    );
  }

  /// `{count} days`
  String daysCount(Object count) {
    return Intl.message(
      '$count days',
      name: 'daysCount',
      desc: '',
      args: [count],
    );
  }

  /// `Due date`
  String get dueDate {
    return Intl.message('Due date', name: 'dueDate', desc: '', args: []);
  }

  /// `Not available`
  String get notAvailable {
    return Intl.message(
      'Not available',
      name: 'notAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get total {
    return Intl.message('Total', name: 'total', desc: '', args: []);
  }

  /// `Send`
  String get send {
    return Intl.message('Send', name: 'send', desc: '', args: []);
  }

  /// `Cancel order`
  String get cancelOrderAction {
    return Intl.message(
      'Cancel order',
      name: 'cancelOrderAction',
      desc: '',
      args: [],
    );
  }

  /// `Cancel this request?`
  String get cancelOrderTitle {
    return Intl.message(
      'Cancel this request?',
      name: 'cancelOrderTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to cancel order #{id}?`
  String cancelOrderConfirmation(Object id) {
    return Intl.message(
      'Are you sure you want to cancel order #$id?',
      name: 'cancelOrderConfirmation',
      desc: '',
      args: [id],
    );
  }

  /// `Send this request?`
  String get sendOrderTitle {
    return Intl.message(
      'Send this request?',
      name: 'sendOrderTitle',
      desc: '',
      args: [],
    );
  }

  /// `Send order #{id}? The borrower's wallet will be charged and the copies will be reserved.`
  String sendOrderConfirmation(Object id) {
    return Intl.message(
      'Send order #$id? The borrower\'s wallet will be charged and the copies will be reserved.',
      name: 'sendOrderConfirmation',
      desc: '',
      args: [id],
    );
  }

  /// `Confirm receipt?`
  String get markReceivedTitle {
    return Intl.message(
      'Confirm receipt?',
      name: 'markReceivedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Mark order #{id} as received?`
  String markReceivedConfirmation(Object id) {
    return Intl.message(
      'Mark order #$id as received?',
      name: 'markReceivedConfirmation',
      desc: '',
      args: [id],
    );
  }

  /// `Mark as received`
  String get markReceived {
    return Intl.message(
      'Mark as received',
      name: 'markReceived',
      desc: '',
      args: [],
    );
  }

  /// `Confirm return?`
  String get markReturnedTitle {
    return Intl.message(
      'Confirm return?',
      name: 'markReturnedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Mark order #{id} as returned and make its copies available again?`
  String markReturnedConfirmation(Object id) {
    return Intl.message(
      'Mark order #$id as returned and make its copies available again?',
      name: 'markReturnedConfirmation',
      desc: '',
      args: [id],
    );
  }

  /// `Mark as returned`
  String get markReturned {
    return Intl.message(
      'Mark as returned',
      name: 'markReturned',
      desc: '',
      args: [],
    );
  }

  /// `Request sent successfully.`
  String get orderSent {
    return Intl.message(
      'Request sent successfully.',
      name: 'orderSent',
      desc: '',
      args: [],
    );
  }

  /// `Request canceled successfully.`
  String get orderCanceled {
    return Intl.message(
      'Request canceled successfully.',
      name: 'orderCanceled',
      desc: '',
      args: [],
    );
  }

  /// `Request marked as received.`
  String get orderMarkedReceived {
    return Intl.message(
      'Request marked as received.',
      name: 'orderMarkedReceived',
      desc: '',
      args: [],
    );
  }

  /// `Request marked as returned.`
  String get orderMarkedReturned {
    return Intl.message(
      'Request marked as returned.',
      name: 'orderMarkedReturned',
      desc: '',
      args: [],
    );
  }

  /// `Unknown book`
  String get unknownBook {
    return Intl.message(
      'Unknown book',
      name: 'unknownBook',
      desc: '',
      args: [],
    );
  }

  /// `Could not load borrow requests. Please try again.`
  String get ordersLoadFailed {
    return Intl.message(
      'Could not load borrow requests. Please try again.',
      name: 'ordersLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not update this request. Please try again.`
  String get orderUpdateFailed {
    return Intl.message(
      'Could not update this request. Please try again.',
      name: 'orderUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Dismiss`
  String get dismiss {
    return Intl.message('Dismiss', name: 'dismiss', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
