import 'package:flutter/material.dart';
import 'package:frontend_admin/config/api_config.dart';

import '../generated/l10n.dart';
import '../models/Book.dart';
import '../theme/app_colors.dart';

class AdminBookCard extends StatelessWidget {
  const AdminBookCard({
    required this.book,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final Book book;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = isArabic ? book.titleAr : book.titleEn;
    final hasCopies = book.availableCopies > 0;

    return Card(
      color: AppColors.background,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.65,
              child: _BookCover(imageUrl: book.imageUrl, title: title),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations.bookAuthor(book.author),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      localizations.rentPriceLabel,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.rentPrice.toStringAsFixed(2),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: hasCopies
                              ? AppColors.success.withValues(alpha: 0.12)
                              : AppColors.error.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          hasCopies
                              ? localizations.availableCopies(
                                  book.availableCopies,
                                )
                              : localizations.outOfStock,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: hasCopies
                                    ? AppColors.success
                                    : AppColors.error,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookCover extends StatelessWidget {
  const _BookCover({required this.imageUrl, required this.title});

  final String? imageUrl;
  final String title;

  @override
  Widget build(BuildContext context) {
    final image = imageUrl;
    if (image == null || image.isEmpty) {
      return const ColoredBox(
        color: AppColors.cardBackground,
        child: Center(
          child: Icon(
            Icons.menu_book_outlined,
            color: AppColors.primary,
            size: 44,
          ),
        ),
      );
    }

    return Image.network(
      ApiConfig.normalizeImageUrl(image),
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      semanticLabel: title, // هي مالها داعي مشان الاعمى يسمع اسم الكتاب
      errorBuilder: (_, _, _) => const ColoredBox(
        color: AppColors.cardBackground,
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: AppColors.primary,
            size: 44,
          ),
        ),
      ),
    );
  }
}
