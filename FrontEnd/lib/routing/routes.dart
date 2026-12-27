abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const verifyPhone = '/verify-phone';
  static const home = '/home';
  static const orders = '/orders';
  static const profile = '/profile';
  static const favorites = '/favorites';
  static const notifications = '/notifications';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';

  static String categoryBooks(int categoryId) =>
      '/categories/$categoryId/books';
}
