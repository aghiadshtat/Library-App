import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../providers/auth_provider.dart';
import '../screens/admin_login_screen.dart';
import '../screens/dashboard_shell.dart';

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
        // إذا كان المستخدم قد تم تسجيل دخوله، يتم عرض شاشة لوحة القيادة
        if (authProvider.isAuthenticated) {
          return const DashboardShell();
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
