import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../generated/l10n.dart';
import '../../models/app_exception.dart';
import '../../providers/auth_provider.dart';
import '../../routing/routes.dart';
import '../../theme/app_colors.dart';
import '../../widgets/auth/auth_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _passwordVisible = false;
  bool _confirmationVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await context.read<AuthProvider>().register(
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmationController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final auth = context.watch<AuthProvider>();
    final error = auth.error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createAccount)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.registerTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.registerSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                    AuthTextField(
                      controller: _nameController,
                      label: l10n.fullName,
                      icon: Icons.badge_outlined,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      onChanged: (_) => auth.clearError(),
                      validator: _requiredValidator(l10n),
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _usernameController,
                      label: l10n.username,
                      icon: Icons.alternate_email,
                      helperText: l10n.usernameHelp,
                      onChanged: (_) => auth.clearError(),
                      serverError: _serverFieldError(error, 'username'),
                      validator: (value) {
                        final username = value?.trim() ?? '';
                        if (username.isEmpty) return l10n.requiredField;
                        if (!RegExp(r'^[a-z0-9_]{3,30}$').hasMatch(username)) {
                          return l10n.usernameInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _phoneController,
                      label: l10n.phoneNumber,
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      onChanged: (_) => auth.clearError(),
                      serverError: _serverFieldError(error, 'phone'),
                      validator: (value) {
                        final phone = value?.trim() ?? '';
                        if (phone.isEmpty) return l10n.requiredField;
                        if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
                          return l10n.phoneInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _passwordController,
                      label: l10n.password,
                      icon: Icons.lock_outline,
                      obscureText: !_passwordVisible,
                      autofillHints: const [AutofillHints.newPassword],
                      onChanged: (_) => auth.clearError(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.requiredField;
                        }
                        if (value.length < 8) return l10n.passwordTooShort;
                        return null;
                      },
                      suffixIcon: IconButton(
                        tooltip: _passwordVisible
                            ? l10n.hidePassword
                            : l10n.showPassword,
                        onPressed: () => setState(
                          () => _passwordVisible = !_passwordVisible,
                        ),
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _confirmationController,
                      label: l10n.confirmPassword,
                      icon: Icons.lock_reset_outlined,
                      obscureText: !_confirmationVisible,
                      autofillHints: const [AutofillHints.newPassword],
                      onChanged: (_) => auth.clearError(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.requiredField;
                        }
                        if (value != _passwordController.text) {
                          return l10n.passwordsDoNotMatch;
                        }
                        return null;
                      },
                      suffixIcon: IconButton(
                        tooltip: _confirmationVisible
                            ? l10n.hidePassword
                            : l10n.showPassword,
                        onPressed: () => setState(
                          () => _confirmationVisible = !_confirmationVisible,
                        ),
                        icon: Icon(
                          _confirmationVisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 16),
                      _RegistrationError(
                        message: _localizedError(context, error),
                        retryable: error.isRetryable,
                        onRetry: _submit,
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: auth.isLoading ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: auth.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.surface,
                                ),
                              )
                            : Text(l10n.registerButton),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l10n.alreadyHaveAccount),
                        TextButton(
                          onPressed: auth.isLoading
                              ? null
                              : () => context.go(AppRoutes.login),
                          child: Text(l10n.loginButton),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  FormFieldValidator<String> _requiredValidator(S l10n) {
    return (value) =>
        value == null || value.trim().isEmpty ? l10n.requiredField : null;
  }

  String? _serverFieldError(AppException? error, String field) {
    final messages = error?.fieldErrors[field];
    return messages == null || messages.isEmpty ? null : messages.first;
  }

  String _localizedError(BuildContext context, AppException error) {
    final l10n = S.of(context);
    return switch (error.type) {
      AppExceptionType.validation => l10n.registrationFailed,
      AppExceptionType.unauthorized => l10n.registrationFailed,
      AppExceptionType.network => l10n.networkError,
      AppExceptionType.timeout => l10n.timeoutError,
      AppExceptionType.server => l10n.serverError,
      AppExceptionType.unknown => l10n.unexpectedError,
    };
  }
}

class _RegistrationError extends StatelessWidget {
  const _RegistrationError({
    required this.message,
    required this.retryable,
    required this.onRetry,
  });

  final String message;
  final bool retryable;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
          if (retryable)
            TextButton(onPressed: onRetry, child: Text(S.of(context).retry)),
        ],
      ),
    );
  }
}
