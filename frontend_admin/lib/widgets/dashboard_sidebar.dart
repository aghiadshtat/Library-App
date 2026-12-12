import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../theme/app_colors.dart';

enum DashboardPage {
  booksCatalog,
  bookForm,
  borrowRequests,
  activityReport,
  usersAndWallets,
  notifications,
}

class DashboardSidebar extends StatelessWidget {
  const DashboardSidebar({
    required this.selectedPage,
    required this.compact,
    required this.onPageSelected,
    required this.onToggleLanguage,
    required this.onLogout,
    super.key,
  });

  final DashboardPage selectedPage;
  final bool compact;
  final ValueChanged<DashboardPage> onPageSelected;
  final VoidCallback onToggleLanguage;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Container(
      width: compact ? 76 : 252,
      color: AppColors.primaryDark,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 20,
                vertical: 22,
              ),
              child: Row(
                mainAxisAlignment: compact
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.local_library_outlined,
                    color: AppColors.surface,
                    size: 30,
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        localizations.adminAppTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.surface,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
                children: [
                  _SidebarItem(
                    label: localizations.booksTitle,
                    icon: Icons.menu_book_outlined,
                    selected: selectedPage == DashboardPage.booksCatalog,
                    compact: compact,
                    onTap: () => onPageSelected(DashboardPage.booksCatalog),
                  ),
                  _SidebarItem(
                    label: localizations.addEditBook,
                    icon: Icons.edit_note_outlined,
                    selected: selectedPage == DashboardPage.bookForm,
                    compact: compact,
                    onTap: () => onPageSelected(DashboardPage.bookForm),
                  ),
                  _SidebarItem(
                    label: localizations.borrowRequests,
                    icon: Icons.assignment_outlined,
                    selected: selectedPage == DashboardPage.borrowRequests,
                    compact: compact,
                    onTap: () => onPageSelected(DashboardPage.borrowRequests),
                  ),
                  _SidebarItem(
                    label: localizations.userActivityReport,
                    icon: Icons.insights_outlined,
                    selected: selectedPage == DashboardPage.activityReport,
                    compact: compact,
                    onTap: () => onPageSelected(DashboardPage.activityReport),
                  ),
                  _SidebarItem(
                    label: localizations.usersAndWallets,
                    icon: Icons.people_outline,
                    selected: selectedPage == DashboardPage.usersAndWallets,
                    compact: compact,
                    onTap: () => onPageSelected(DashboardPage.usersAndWallets),
                  ),
                  _SidebarItem(
                    label: localizations.notifications,
                    icon: Icons.notifications_outlined,
                    selected: selectedPage == DashboardPage.notifications,
                    compact: compact,
                    onTap: () => onPageSelected(DashboardPage.notifications),
                  ),
                ],
              ),
            ),
            Divider(color: AppColors.surface.withValues(alpha: 0.22)),
            if (compact)
              _CompactSidebarActions(
                languageLabel: _languageLabel(localizations, context),
                logoutLabel: localizations.logoutButton,
                onToggleLanguage: onToggleLanguage,
                onLogout: onLogout,
              )
            else
              _FullSidebarActions(
                languageLabel: _languageLabel(localizations, context),
                logoutLabel: localizations.logoutButton,
                onToggleLanguage: onToggleLanguage,
                onLogout: onLogout,
              ),
          ],
        ),
      ),
    );
  }

  String _languageLabel(S localizations, BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'ar'
        ? localizations.switchToEnglish
        : localizations.switchToArabic;
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = selected
        ? AppColors.textPrimary
        : AppColors.surface;

    final item = Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: selected ? AppColors.cardBackground : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: compact
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 14),
                  child: Icon(icon, color: foregroundColor, size: 21),
                ),
                if (!compact)
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foregroundColor,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                if (!compact) const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );

    return compact ? Tooltip(message: label, child: item) : item;
  }
}

class _CompactSidebarActions extends StatelessWidget {
  const _CompactSidebarActions({
    required this.languageLabel,
    required this.logoutLabel,
    required this.onToggleLanguage,
    required this.onLogout,
  });

  final String languageLabel;
  final String logoutLabel;
  final VoidCallback onToggleLanguage;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          tooltip: languageLabel,
          onPressed: onToggleLanguage,
          icon: const Icon(Icons.language),
          color: AppColors.surface,
        ),
        IconButton(
          tooltip: logoutLabel,
          onPressed: onLogout,
          icon: const Icon(Icons.logout),
          color: AppColors.surface,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _FullSidebarActions extends StatelessWidget {
  const _FullSidebarActions({
    required this.languageLabel,
    required this.logoutLabel,
    required this.onToggleLanguage,
    required this.onLogout,
  });

  final String languageLabel;
  final String logoutLabel;
  final VoidCallback onToggleLanguage;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.surface,
                alignment: AlignmentDirectional.centerStart,
              ),
              onPressed: onToggleLanguage,
              icon: const Icon(Icons.language),
              label: Text(languageLabel),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.surface,
                alignment: AlignmentDirectional.centerStart,
              ),
              onPressed: onLogout,
              icon: const Icon(Icons.logout),
              label: Text(logoutLabel),
            ),
          ),
        ],
      ),
    );
  }
}
