import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/categories/category_books_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/notifications/notifications_page.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/verify_phone_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import 'routes.dart';

GoRouter createAppRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authProvider,
    redirect: (context, state) {
      final location = state.matchedLocation;

      final isAuthPage =
          location == AppRoutes.login ||
          location == AppRoutes.register ||
          location == AppRoutes.forgotPassword ||
          location == AppRoutes.resetPassword;

      final isVerifyPage = location == AppRoutes.verifyPhone;

      // 1. Wait until session restoration finishes.
      if (!authProvider.isInitialized) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      // 2. User is not logged in.
      if (!authProvider.isAuthenticated) {
        if (isAuthPage) {
          return null;
        }

        return AppRoutes.login;
      }

      // 3. User is logged in but phone is not verified.
      if (!authProvider.isPhoneVerified) {
        return isVerifyPage ? null : AppRoutes.verifyPhone;
      }

      // 4. User is logged in and phone is verified.
      if (isAuthPage || isVerifyPage || location == AppRoutes.splash) {
        return AppRoutes.home;
      }

      // 5. Allow access to the requested page.
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/categories/:categoryId/books',
        builder: (context, state) => CategoryBooksScreen(
          categoryId: int.parse(state.pathParameters['categoryId']!),
          categoryName: state.uri.queryParameters['name'] ?? 'Category books',
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyPhone,
        builder: (context, state) => const VerifyPhoneScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) {
          final phone = state.extra as String;

          return ResetPasswordScreen(phone: phone);
        },
      ),
    ],
  );
}
