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

  /// `Book Library`
  String get appTitle {
    return Intl.message('Book Library', name: 'appTitle', desc: '', args: []);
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

  /// `Notifications`
  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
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

  /// `View all`
  String get viewAll {
    return Intl.message('View all', name: 'viewAll', desc: '', args: []);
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

  /// `Unavailable`
  String get bookUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'bookUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Add to favorites`
  String get addToFavorites {
    return Intl.message(
      'Add to favorites',
      name: 'addToFavorites',
      desc: '',
      args: [],
    );
  }

  /// `Remove from favorites`
  String get removeFromFavorites {
    return Intl.message(
      'Remove from favorites',
      name: 'removeFromFavorites',
      desc: '',
      args: [],
    );
  }

  /// `Add to cart`
  String get addToCart {
    return Intl.message('Add to cart', name: 'addToCart', desc: '', args: []);
  }

  /// `Open cart`
  String get openCart {
    return Intl.message('Open cart', name: 'openCart', desc: '', args: []);
  }

  /// `Home`
  String get home {
    return Intl.message('Home', name: 'home', desc: '', args: []);
  }

  /// `Orders`
  String get orders {
    return Intl.message('Orders', name: 'orders', desc: '', args: []);
  }

  /// `Favorites`
  String get favorites {
    return Intl.message('Favorites', name: 'favorites', desc: '', args: []);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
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

  /// `All {category} books will be shown later.`
  String categoryBooksAddedLater(Object category) {
    return Intl.message(
      'All $category books will be shown later.',
      name: 'categoryBooksAddedLater',
      desc: '',
      args: [category],
    );
  }

  /// `No more copies of this book are available.`
  String get noMoreCopiesAvailable {
    return Intl.message(
      'No more copies of this book are available.',
      name: 'noMoreCopiesAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Added "{bookTitle}" to your cart.`
  String bookAddedToCart(Object bookTitle) {
    return Intl.message(
      'Added "$bookTitle" to your cart.',
      name: 'bookAddedToCart',
      desc: '',
      args: [bookTitle],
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

  /// `Category: {category}`
  String bookCategory(Object category) {
    return Intl.message(
      'Category: $category',
      name: 'bookCategory',
      desc: '',
      args: [category],
    );
  }

  /// `Rental fee: {fee}`
  String bookRentalFee(Object fee) {
    return Intl.message(
      'Rental fee: $fee',
      name: 'bookRentalFee',
      desc: '',
      args: [fee],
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

  /// `Cart`
  String get cart {
    return Intl.message('Cart', name: 'cart', desc: '', args: []);
  }

  /// `Your cart is empty.`
  String get cartEmpty {
    return Intl.message(
      'Your cart is empty.',
      name: 'cartEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Remove from cart`
  String get removeFromCart {
    return Intl.message(
      'Remove from cart',
      name: 'removeFromCart',
      desc: '',
      args: [],
    );
  }

  /// `Estimated total: {total}`
  String estimatedTotal(Object total) {
    return Intl.message(
      'Estimated total: $total',
      name: 'estimatedTotal',
      desc: '',
      args: [total],
    );
  }

  /// `Fiction`
  String get categoryFiction {
    return Intl.message('Fiction', name: 'categoryFiction', desc: '', args: []);
  }

  /// `Science`
  String get categoryScience {
    return Intl.message('Science', name: 'categoryScience', desc: '', args: []);
  }

  /// `History`
  String get categoryHistory {
    return Intl.message('History', name: 'categoryHistory', desc: '', args: []);
  }

  /// `Literature`
  String get categoryLiterature {
    return Intl.message(
      'Literature',
      name: 'categoryLiterature',
      desc: '',
      args: [],
    );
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
