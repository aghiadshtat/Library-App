import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../providers/locale_provider.dart';

class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final localizations = S.of(context);
    final label = localeProvider.locale.languageCode == 'ar'
        ? localizations.switchToEnglish
        : localizations.switchToArabic;

    return TextButton.icon(
      onPressed: localeProvider.toggle,
      icon: const Icon(Icons.language),
      label: Text(label),
    );
  }
}
