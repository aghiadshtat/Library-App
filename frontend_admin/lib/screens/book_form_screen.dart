import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../models/Book.dart';
import '../theme/app_colors.dart';

class BookFormScreen extends StatelessWidget {
  const BookFormScreen({required this.book, super.key});

  final Book? book;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final bookTitle = book == null
        ? null
        : isArabic
        ? book!.titleAr
        : book!.titleEn;

    return DashboardPlaceholderScreen(
      title: localizations.addEditBook,
      message: localizations.pageAddedLater,
      icon: Icons.edit_note_outlined,
      detail: bookTitle,
    );
  }
}

class DashboardPlaceholderScreen extends StatelessWidget {
  const DashboardPlaceholderScreen({
    required this.title,
    required this.message,
    required this.icon,
    this.detail,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 48, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      detail!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
