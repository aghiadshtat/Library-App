import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/categories/category_books_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/notifications/notifications_page.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/splash_screen.dart';
import 'routes.dart';

GoRouter createAppRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authProvider,
    redirect: (context, state) {
      final location = state.matchedLocation;// the defult location of the page that the user is trying to access
      final isAuthPage =
          location == AppRoutes.login || location == AppRoutes.register;

      if (!authProvider.isInitialized) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }
      if (authProvider.isAuthenticated) {
        return isAuthPage || location == AppRoutes.splash
            ? AppRoutes.home
            : null;
      }
      if (isAuthPage) {
        return null;
      }
      if(authProvider.isIdle){
        return AppRoutes.login;
      }
      return AppRoutes.login;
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
          categoryName:
              state.uri.queryParameters['name'] ?? 'Category books',
        ),
      ),
    ],
  );
}
