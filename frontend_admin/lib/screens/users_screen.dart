import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/auth_user.dart';
import '../models/app_exception.dart';
import '../providers/users_provider.dart';
import '../theme/app_colors.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key, this.onUserSelected});

  final ValueChanged<AuthUser>? onUserSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Consumer<UsersProvider>(
      builder: (context, provider, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 720;
            return Padding(
              padding: EdgeInsets.all(compact ? 16 : 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _UsersHeading(total: provider.total, compact: compact),
                  const SizedBox(height: 20),
                  if (provider.error != null && provider.users.isNotEmpty)
                    _UsersErrorBanner(
                      message: _errorMessage(localizations, provider.error!),
                      onRetry: provider.retry,
                    ),
                  if (provider.isLoading && provider.users.isNotEmpty)
                    const LinearProgressIndicator(color: AppColors.primary, backgroundColor: AppColors.background),
                  if (provider.isLoading && provider.users.isEmpty)
                    Expanded(
                      child: _UsersLoading(message: localizations.loadingUsers),
                    )
                  else if (provider.status == UsersStatus.error &&
                      provider.users.isEmpty)
                    Expanded(
                      child: _UsersErrorView(
                        message: _errorMessage(localizations, provider.error!),
                        onRetry: provider.retry,
                      ),
                    )
                  else if (provider.users.isEmpty)
                    Expanded(
                      child: Center(
                        child: Text(
                          provider.searchQuery.isEmpty
                              ? localizations.noUsers
                              : localizations.noUsersMatchSearch,
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: _UsersCard(
                        provider: provider,
                        compact: compact,
                        onUserSelected: onUserSelected,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _errorMessage(S localizations, AppException error) {
    return switch (error.type) {
      AppExceptionType.unauthorized ||
      AppExceptionType.sessionExpired => localizations.sessionExpired,
      AppExceptionType.forbidden => localizations.adminAccessDenied,
      AppExceptionType.network => localizations.networkError,
      AppExceptionType.timeout => localizations.timeoutError,
      AppExceptionType.server => localizations.serverError,
      AppExceptionType.validation ||
      AppExceptionType.conflict ||
      AppExceptionType.unknown => localizations.usersLoadFailed,
    };
  }
}

class _UsersHeading extends StatelessWidget {
  const _UsersHeading({required this.total, required this.compact});

  final int total;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            localizations.usersAndWallets,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: compact ? 21 : 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          localizations.totalUsers(total),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _UsersCard extends StatelessWidget {
  const _UsersCard({
    required this.provider,
    required this.compact,
    required this.onUserSelected,
  });

  final UsersProvider provider;
  final bool compact;
  final ValueChanged<AuthUser>? onUserSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (compact) {
                  return ListView.separated(
                    itemCount: provider.users.length,
                    itemBuilder: (context, index) => _MobileUserRow(
                      user: provider.users[index],
                      provider: provider,
                      onUserSelected: onUserSelected,
                    ),
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppColors.border),
                  );
                }

                final tableWidth = constraints.maxWidth < 790
                    ? 790.0
                    : constraints.maxWidth;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        _DesktopTableHeader(),
                        Expanded(
                          child: ListView.builder(
                            itemCount: provider.users.length,
                            itemBuilder: (context, index) => _DesktopUserRow(
                              user: provider.users[index],
                              index: index,
                              provider: provider,
                              onUserSelected: onUserSelected,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          _UsersPagination(provider: provider),
        ],
      ),
    );
  }
}

class _DesktopTableHeader extends StatelessWidget {
  const _DesktopTableHeader();

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Container(
      height: 48,
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(flex: 2, child: _HeaderText(localizations.userName)),
          Expanded(flex: 2, child: _HeaderText(localizations.phoneNumber)),
          Expanded(flex: 2, child: _HeaderText(localizations.address)),
          Expanded(flex: 2, child: _HeaderText(localizations.walletBalance)),
          Expanded(flex: 2, child: _HeaderText(localizations.operations)),
        ],
      ),
    );
  }
}

class _HeaderText extends StatelessWidget {
  const _HeaderText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  );
}

class _DesktopUserRow extends StatelessWidget {
  const _DesktopUserRow({
    required this.user,
    required this.index,
    required this.provider,
    required this.onUserSelected,
  });

  final AuthUser user;
  final int index;
  final UsersProvider provider;
  final ValueChanged<AuthUser>? onUserSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return SizedBox(
      height: 60,
      child: Material(
        color: index.isEven ? AppColors.surface : AppColors.background,
        child: InkWell(
          onTap: onUserSelected == null ? null : () => onUserSelected!(user),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    user.phone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    user.address ?? localizations.undefinedAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: user.address == null
                        ? const TextStyle(color: AppColors.textSecondary)
                        : null,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(_formatBalance(context, user.balance)),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _AddFundsButton(
                      user: user,
                      busy: provider.fundingUserId != null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileUserRow extends StatelessWidget {
  const _MobileUserRow({
    required this.user,
    required this.provider,
    required this.onUserSelected,
  });

  final AuthUser user;
  final UsersProvider provider;
  final ValueChanged<AuthUser>? onUserSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onUserSelected == null ? null : () => onUserSelected!(user),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(_formatBalance(context, user.balance)),
                ],
              ),
              const SizedBox(height: 6),
              Text(user.phone, textDirection: TextDirection.ltr),
              const SizedBox(height: 4),
              Text(
                user.address ?? localizations.undefinedAddress,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _AddFundsButton(
                  user: user,
                  busy: provider.fundingUserId != null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddFundsButton extends StatelessWidget {
  const _AddFundsButton({required this.user, required this.busy});

  final AuthUser user;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return FilledButton.icon(
      onPressed: busy ? null : () => _openFundingDialog(context, user),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFAA8543),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        minimumSize: const Size(0, 38),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.add, size: 18),
      label: Text(localizations.addFunds),
    );
  }
}

Future<void> _openFundingDialog(BuildContext context, AuthUser user) async {
  final localizations = S.of(context);
  final amount = await showDialog<double>(
    context: context,
    builder: (dialogContext) => _FundingDialog(localizations: localizations),
  );
  if (amount == null || !context.mounted) {
    return;
  }

  final provider = context.read<UsersProvider>();
  final succeeded = await provider.addFunds(userId: user.id, amount: amount);
  if (!context.mounted) {
    return;
  }
  final message = succeeded
      ? S.of(context).walletFundSuccess
      : _fundingErrorMessage(S.of(context), provider.fundingError);
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class _FundingDialog extends StatefulWidget {
  const _FundingDialog({required this.localizations});

  final S localizations;

  @override
  State<_FundingDialog> createState() => _FundingDialogState();
}

class _FundingDialogState extends State<_FundingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = widget.localizations;
    return AlertDialog(
      title: Text(localizations.walletFundTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _amountController,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: localizations.walletFundAmount,
            prefixIcon: const Icon(Icons.payments_outlined),
          ),
          validator: (value) {
            final raw = value?.trim() ?? '';
            final amount = double.tryParse(raw);
            final decimalPlaces = raw.contains('.')
                ? raw.split('.').last.length
                : 0;
            if (amount == null ||
                !amount.isFinite ||
                amount <= 0 ||
                amount > 99999999.99 ||
                decimalPlaces > 2) {
              return localizations.walletFundInvalidAmount;
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localizations.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(localizations.addFunds)),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(double.parse(_amountController.text.trim()));
  }
}

String _fundingErrorMessage(S localizations, AppException? error) {
  if (error == null) {
    return localizations.walletFundFailed;
  }
  return switch (error.type) {
    AppExceptionType.unauthorized ||
    AppExceptionType.sessionExpired => localizations.sessionExpired,
    AppExceptionType.forbidden => localizations.adminAccessDenied,
    AppExceptionType.network => localizations.networkError,
    AppExceptionType.timeout => localizations.timeoutError,
    AppExceptionType.server => localizations.serverError,
    AppExceptionType.validation ||
    AppExceptionType.conflict ||
    AppExceptionType.unknown => localizations.walletFundFailed,
  };
}

String _formatBalance(BuildContext context, double? balance) {
  if (balance == null) {
    return S.of(context).notAvailable;
  }
  final locale = Localizations.localeOf(context).toString();
  final formatted = intl.NumberFormat('#,##0.##', locale).format(balance);
  return S.of(context).formattedBalance(formatted);
}

class _UsersPagination extends StatelessWidget {
  const _UsersPagination({required this.provider});

  final UsersProvider provider;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final firstPage = (provider.currentPage - 2)
        .clamp(1, provider.lastPage)
        .toInt();
    final lastVisiblePage = (provider.currentPage + 2)
        .clamp(1, provider.lastPage)
        .toInt();
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Text(
            localizations.usersOnPage(provider.perPage),
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: localizations.previousPage,
                onPressed:
                    provider.isLoading ||
                        provider.prevPageUrl == null ||
                        provider.currentPage <= 1
                    ? null
                    : () => provider.loadPage(provider.currentPage - 1),
                icon: Icon(isRtl ? Icons.chevron_right : Icons.chevron_left),
              ),
              for (var page = firstPage; page <= lastVisiblePage; page++)
                _PageButton(
                  page: page,
                  selected: page == provider.currentPage,
                  onPressed: provider.isLoading
                      ? null
                      : () => provider.loadPage(page),
                ),
              IconButton(
                tooltip: localizations.nextPage,
                onPressed:
                    provider.isLoading ||
                        provider.nextPageUrl == null ||
                        provider.currentPage >= provider.lastPage
                    ? null
                    : () => provider.loadPage(provider.currentPage + 1),
                icon: Icon(isRtl ? Icons.chevron_left : Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.page,
    required this.selected,
    required this.onPressed,
  });

  final int page;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: SizedBox(
        width: 36,
        height: 36,
        child: selected
            ? FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  padding: EdgeInsets.zero,
                ),
                onPressed: onPressed,
                child: Text('$page'),
              )
            : TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: onPressed,
                child: Text('$page'),
              ),
      ),
    );
  }
}

class _UsersLoading extends StatelessWidget {
  const _UsersLoading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 14),
        Text(message),
      ],
    ),
  );
}

class _UsersErrorView extends StatelessWidget {
  const _UsersErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 40),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(localizations.retry)),
        ],
      ),
    );
  }
}

class _UsersErrorBanner extends StatelessWidget {
  const _UsersErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Card(
      color: AppColors.error.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            TextButton(onPressed: onRetry, child: Text(localizations.retry)),
          ],
        ),
      ),
    );
  }
}
