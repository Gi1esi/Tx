import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../onboarding/domain/supported_providers.dart';
import '../domain/account.dart';
import 'accounts_provider.dart';

// ── Screen ────────────────────────────────────────────────────────────────────

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsStreamProvider);
    final active        = ref.watch(activeAccountStreamProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(HugeIcons.strokeRoundedArrowLeft01,
                        color: AppColors.textPrimary),
                  ),
                  AppSpacing.hGapMd,
                  Text('Accounts', style: AppTextStyles.headingMedium),
                ],
              ),
            ),
            AppSpacing.gapX2l,

            Expanded(
              child: accountsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (accounts) => ListView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2l),
                  children: [
                    ...accounts.map((acc) => _AccountTile(
                          account: acc,
                          isActive: acc.id == active?.id,
                          canDelete: accounts.length > 1,
                        )),
                    AppSpacing.gapX2l,
                    // Add account button
                    GestureDetector(
                      onTap: () => _showAccountSheet(context, ref),
                      child: Container(
                        padding: AppSpacing.cardPadding,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.cardRadius,
                          border: Border.all(
                              color: AppColors.primary.withValues(alpha: .4),
                              style: BorderStyle.solid),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(HugeIcons.strokeRoundedAdd01,
                                size: 16, color: AppColors.primary),
                            AppSpacing.hGapSm,
                            Text('Add Account',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: AppColors.primary,
                                  letterSpacing: 0,
                                )),
                          ],
                        ),
                      ),
                    ),
                    AppSpacing.gapX3l,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountSheet(BuildContext context, WidgetRef ref,
      {Account? existing}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.sheetRadius),
      builder: (_) => _AccountSheet(existing: existing),
    );
  }
}

// ── Account tile ──────────────────────────────────────────────────────────────

class _AccountTile extends ConsumerWidget {
  const _AccountTile({
    required this.account,
    required this.isActive,
    required this.canDelete,
  });
  final Account account;
  final bool    isActive;
  final bool    canDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(accountsNotifierProvider.notifier);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.surfaceBorder,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primaryMuted
                  : AppColors.surfaceHigh,
              borderRadius: AppRadius.inputRadius,
            ),
            child: Icon(
              account.accountType == AccountType.mobileMoney
                  ? HugeIcons.strokeRoundedSmartPhone01
                  : HugeIcons.strokeRoundedBank,
              size: 20,
              color: isActive
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
          ),
          AppSpacing.hGapMd,

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(account.name, style: AppTextStyles.labelLarge),
                  if (isActive) ...[
                    AppSpacing.hGapSm,
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs / 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryMuted,
                        borderRadius: AppRadius.chipRadius,
                      ),
                      child: Text('Active',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 9,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          )),
                    ),
                  ],
                ]),
                Text(
                  '${account.bankName} · ${account.accountNumber}',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          // Actions
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Set active
              if (!isActive)
                GestureDetector(
                  onTap: () => notifier.setActive(account.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: AppRadius.chipRadius,
                      border: Border.all(color: AppColors.surfaceBorder),
                    ),
                    child: Text('Use',
                        style: AppTextStyles.bodySmall
                            .copyWith(fontWeight: FontWeight.w600)),
                  ),
                ),
              AppSpacing.hGapSm,
              // Edit
              GestureDetector(
                onTap: () => showModalBottomSheet(
                  context: context,
                  backgroundColor: AppColors.surface,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.sheetRadius),
                  builder: (_) => _AccountSheet(existing: account),
                ),
                child: const Icon(HugeIcons.strokeRoundedEdit01,
                    size: 18, color: AppColors.textSecondary),
              ),
              // Delete
              if (canDelete) ...[
                AppSpacing.hGapSm,
                GestureDetector(
                  onTap: () => _confirmDelete(context, ref),
                  child: const Icon(HugeIcons.strokeRoundedDelete01,
                      size: 18, color: AppColors.expense),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: AppRadius.cardRadius),
        title: Text('Delete "${account.name}"?',
            style: AppTextStyles.labelLarge),
        content: Text(
          'This will permanently delete all transactions linked to this account.',
          style: AppTextStyles.bodySmall
              .copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(accountsNotifierProvider.notifier)
                  .deleteAccount(account.id);
              Navigator.pop(context);
            },
            child: Text('Delete',
                style: TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );
  }
}

// ── Add / Edit sheet ──────────────────────────────────────────────────────────

class _AccountSheet extends ConsumerStatefulWidget {
  const _AccountSheet({this.existing});
  final Account? existing;

  @override
  ConsumerState<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends ConsumerState<_AccountSheet> {
  final _nameCtrl   = TextEditingController();
  final _numberCtrl = TextEditingController();
  SupportedProvider? _provider;
  String? _error;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final acc = widget.existing!;
      _nameCtrl.text   = acc.name;
      _numberCtrl.text = acc.accountNumber;
      _provider = kSupportedProviders
          .where((p) => p.name == acc.bankName)
          .firstOrNull;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _numberCtrl.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _nameCtrl.text.trim().isNotEmpty &&
      _numberCtrl.text.trim().isNotEmpty &&
      _provider != null;

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() { _saving = true; _error = null; });

    try {
      final notifier = ref.read(accountsNotifierProvider.notifier);
      if (_isEdit) {
        await notifier.updateAccount(widget.existing!.copyWith(
          name:          _nameCtrl.text.trim(),
          accountNumber: _numberCtrl.text.trim(),
          bankName:      _provider!.name,
          smsSenderId:   _provider!.smsSenderId,
          accountType:   _provider!.accountType,
        ));
      } else {
        await notifier.addAccount(Account(
          id:            const Uuid().v4(),
          name:          _nameCtrl.text.trim(),
          accountNumber: _numberCtrl.text.trim(),
          bankName:      _provider!.name,
          smsSenderId:   _provider!.smsSenderId,
          accountType:   _provider!.accountType,
          currency:      'MWK',
          isActive:      false,
          createdAt:     DateTime.now(),
        ));
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() { _error = e.toString(); _saving = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.x2l,
        right: AppSpacing.x2l,
        top: AppSpacing.x2l,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.x3l,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.surfaceBorder,
                    borderRadius: AppRadius.chipRadius),
              ),
            ),
            AppSpacing.gapX2l,
            Text(_isEdit ? 'Edit Account' : 'Add Account',
                style: AppTextStyles.headingMedium),
            AppSpacing.gapX2l,

            // Provider picker
            Text('Bank / Provider', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,
            ...kSupportedProviders.map((p) {
              final selected = _provider?.name == p.name;
              return GestureDetector(
                onTap: () => setState(() => _provider = p),
                child: Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryMuted
                        : AppColors.surfaceHigh,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : AppColors.surfaceBorder,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(children: [
                    Icon(
                      p.accountType == AccountType.mobileMoney
                          ? HugeIcons.strokeRoundedSmartPhone01
                          : HugeIcons.strokeRoundedBank,
                      size: 18,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    AppSpacing.hGapMd,
                    Expanded(
                        child: Text(p.name,
                            style: AppTextStyles.labelMedium.copyWith(
                              letterSpacing: 0,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ))),
                    if (selected)
                      const Icon(HugeIcons.strokeRoundedCheckmarkCircle01,
                          size: 16, color: AppColors.primary),
                  ]),
                ),
              );
            }),

            AppSpacing.gapX2l,
            Text('Details', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,

            // Account number
            TextField(
              controller: _numberCtrl,
              keyboardType: TextInputType.number,
              style: AppTextStyles.bodyLarge,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _provider?.numberLabel ?? 'Account / Phone Number',
                hintText:  _provider?.numberHint  ?? 'e.g. 1007135544',
                prefixIcon: const Icon(HugeIcons.strokeRoundedBank),
              ),
            ),
            AppSpacing.gapMd,

            // Nickname
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              style: AppTextStyles.bodyLarge,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Account Nickname',
                hintText: 'e.g. NBM Savings',
                prefixIcon: Icon(HugeIcons.strokeRoundedEdit01),
              ),
            ),

            if (_error != null) ...[
              AppSpacing.gapMd,
              Text(_error!,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.expense)),
            ],

            AppSpacing.gapX3l,

            ElevatedButton(
              onPressed: _canSave && !_saving ? _save : null,
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: AppColors.surfaceHigh,
                disabledForegroundColor: AppColors.textDisabled,
              ),
              child: _saving
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.textInverse))
                  : Text(_isEdit ? 'Save Changes' : 'Add Account'),
            ),
          ],
        ),
      ),
    );
  }
}