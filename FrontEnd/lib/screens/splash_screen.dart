import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final error = auth.error;
    final l10n = S.of(context);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: error == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 44,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _localizedError(context, error),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: auth.restoreSession,
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  String _localizedError(BuildContext context, AppException error) {
    final l10n = S.of(context);
    return switch (error.type) {
      AppExceptionType.network => l10n.networkError,
      AppExceptionType.timeout => l10n.timeoutError,
      AppExceptionType.server => l10n.serverError,
      _ => l10n.unexpectedError,
    };
  }
}
