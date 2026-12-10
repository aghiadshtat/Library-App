import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../providers/auth_provider.dart';
import '../screens/admin_login_screen.dart';
import '../theme/app_colors.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/language_toggle_button.dart';
// صفحة البوابة للمصادقة، تتحقق مما إذا كان المستخدم قد تم تسجيل دخوله أم لا وتعرض الشاشة المناسبة بناءً على حالة المصادقة.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // إذا كانت حالة المصادقة في مرحلة التهيئة، يتم عرض شاشة تحميل الجلسة
        if (authProvider.status == AuthStatus.initializing) {
          return const _SessionLoadingScreen();
        }
        // إذا كان المستخدم قد تم تسجيل دخوله، يتم عرض شاشة الترحيب (لازم تكون الكتب)
        if (authProvider.isAuthenticated) {
          return const _AdminLandingScreen();
        }
        // إذا لم يكن المستخدم قد تم تسجيل دخوله، يتم عرض شاشة تسجيل الدخول
        return const AdminLoginScreen();
      },
    );
  }
}

class _SessionLoadingScreen extends StatelessWidget {
  const _SessionLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(localizations.adminAppTitle),
          ],
        ),
      ),
    );
  }
}

class _AdminLandingScreen extends StatelessWidget {
  const _AdminLandingScreen();

  Future<void> _logout(BuildContext context) async {
    try {
      await context.read<AuthProvider>().logout();
    } on AppException catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(S.of(context), error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.adminAppTitle),
        actions: [
          const LanguageToggleButton(),// لم اجده الى الان
          IconButton(
            tooltip: localizations.logoutButton,
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.admin_panel_settings_outlined,
                color: AppColors.primary,
                size: 56,
              ),
              const SizedBox(height: 16),
              Text(
                localizations.welcomeAdmin(user?.name ?? ''),
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                localizations.adminDashboardComingSoon,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
