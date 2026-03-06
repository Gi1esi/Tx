import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../accounts/presentation/accounts_provider.dart';
import '../../categories/domain/category.dart';
import '../../categories/presentation/categories_provider.dart';
import '../domain/transaction.dart';
import '../presentation/transactions_provider.dart';

// ── Entry point ───────────────────────────────────────────────────────────────

Future<void> showAddTransactionSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
    builder: (_) => const _AddTransactionSheet(),
  );
}

// ── Sheet ─────────────────────────────────────────────────────────────────────

class _AddTransactionSheet extends ConsumerStatefulWidget {
  const _AddTransactionSheet();

  @override
  ConsumerState<_AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<_AddTransactionSheet> {
  final _amountController = TextEditingController();
  final _descController   = TextEditingController();

  TransactionType _type        = TransactionType.debit;
  Category?       _category;
  DateTime        _date        = DateTime.now();
  bool            _saving      = false;
  String?         _amountError;

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: AppSpacing.sheetPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Handle ──────────────────────────────────────────────────────
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceBorder,
                  borderRadius: AppRadius.chipRadius,
                ),
              ),
            ),
            AppSpacing.gapX2l,

            // ── Title ────────────────────────────────────────────────────────
            Text('Add Transaction', style: AppTextStyles.headingMedium),
            AppSpacing.gapX2l,

            // ── Type toggle ──────────────────────────────────────────────────
            _TypeToggle(
              selected: _type,
              onChanged: (t) => setState(() => _type = t),
            ),
            AppSpacing.gapX2l,

            // ── Amount ───────────────────────────────────────────────────────
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              style: AppTextStyles.amountMedium.copyWith(
                color: _type == TransactionType.debit
                    ? AppColors.expense
                    : AppColors.income,
              ),
              autofocus: true,
              onChanged: (_) => setState(() => _amountError = null),
              decoration: InputDecoration(
                labelText: 'Amount (MWK)',
                errorText: _amountError,
                prefixIcon: Icon(
                  _type == TransactionType.debit
                      ? AppIcons.moneyOut
                      : AppIcons.moneyIn,
                  color: _type == TransactionType.debit
                      ? AppColors.expense
                      : AppColors.income,
                ),
              ),
            ),
            AppSpacing.gapLg,

            // ── Description ──────────────────────────────────────────────────
            TextField(
              controller: _descController,
              textCapitalization: TextCapitalization.sentences,
              style: AppTextStyles.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'e.g. Grocery shopping',
                prefixIcon: const Icon(HugeIcons.strokeRoundedEdit01),
              ),
            ),
            AppSpacing.gapLg,

            // ── Category ─────────────────────────────────────────────────────
            Text('Category', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,
            categoriesAsync.when(
              loading: () => const SizedBox(height: 48),
              error: (_, __) => const SizedBox.shrink(),
              data: (cats) {
                // Filter by transaction type
                final filtered = cats.where((c) {
                  if (_type == TransactionType.debit) {
                    return c.categoryType == CategoryType.expense ||
                        c.categoryType == CategoryType.both;
                  } else {
                    return c.categoryType == CategoryType.income ||
                        c.categoryType == CategoryType.both;
                  }
                }).toList();

                return SizedBox(
                  height: 80,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => AppSpacing.hGapSm,
                    itemBuilder: (_, i) {
                      final cat = filtered[i];
                      final isSelected = _category?.id == cat.id;
                      final color = AppColors.fromHex(cat.colorHex);
                      return GestureDetector(
                        onTap: () => setState(() =>
                            _category = isSelected ? null : cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 64,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.muted(color)
                                : AppColors.surfaceHigh,
                            borderRadius: AppRadius.cardRadius,
                            border: Border.all(
                              color: isSelected
                                  ? color
                                  : AppColors.surfaceBorder,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                AppIcons.get(cat.iconName),
                                size: 22,
                                color: isSelected
                                    ? color
                                    : AppColors.textSecondary,
                              ),
                              AppSpacing.gapXs,
                              Text(
                                cat.name,
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 9,
                                  color: isSelected
                                      ? color
                                      : AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            AppSpacing.gapLg,

            // ── Date & Time ───────────────────────────────────────────────────
            Text('Date & Time', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: AppSpacing.cardPadding,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: AppRadius.inputRadius,
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(HugeIcons.strokeRoundedCalendar01,
                              size: 16, color: AppColors.textSecondary),
                          AppSpacing.hGapSm,
                          Expanded(
                            child: Text(
                              AppFormatters.dateMedium(_date),
                              style: AppTextStyles.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AppSpacing.hGapMd,
                Expanded(
                  child: GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: AppSpacing.cardPadding,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: AppRadius.inputRadius,
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(HugeIcons.strokeRoundedClock01,
                              size: 16, color: AppColors.textSecondary),
                          AppSpacing.hGapSm,
                          Text(
                            _formatTime(_date),
                            style: AppTextStyles.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.gapX3l,

            // ── Save button ──────────────────────────────────────────────────
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _type == TransactionType.debit
                    ? AppColors.expense
                    : AppColors.income,
              ),
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      _type == TransactionType.debit
                          ? 'Add Expense'
                          : 'Add Income',
                    ),
            ),
            AppSpacing.gapMd,
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 730)),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _date = DateTime(
            picked.year, picked.month, picked.day,
            _date.hour, _date.minute,
          ));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _date = DateTime(
            _date.year, _date.month, _date.day,
            picked.hour, picked.minute,
          ));
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  Future<void> _save() async {
    final rawAmount = _amountController.text.trim();
    if (rawAmount.isEmpty) {
      setState(() => _amountError = 'Enter an amount');
      return;
    }

    final amount = double.tryParse(rawAmount);
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'Enter a valid amount');
      return;
    }

    final desc = _descController.text.trim();
    final activeAccount = ref.read(activeAccountStreamProvider).value;
    if (activeAccount == null) return;

    setState(() => _saving = true);

    final tx = Transaction(
      id: const Uuid().v4(),
      accountId: activeAccount.id,
      amount: amount,
      transactionType: _type,
      description: desc.isEmpty
          ? (_type == TransactionType.debit ? 'Expense' : 'Income')
          : desc,
      originalDescription: desc,
      categoryId: _category?.id,
      transactionDate: _date,
      createdAt: DateTime.now(),
      source: TransactionSource.manual,
    );

    await ref.read(transactionsNotifierProvider.notifier).addTransaction(tx);

    if (mounted) Navigator.pop(context);
  }
}

// ── Type toggle ───────────────────────────────────────────────────────────────

class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.selected, required this.onChanged});

  final TransactionType selected;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _ToggleOption(
            label: 'Expense',
            icon: AppIcons.moneyOut,
            color: AppColors.expense,
            isSelected: selected == TransactionType.debit,
            onTap: () => onChanged(TransactionType.debit),
          ),
          _ToggleOption(
            label: 'Income',
            icon: AppIcons.moneyIn,
            color: AppColors.income,
            isSelected: selected == TransactionType.credit,
            onTap: () => onChanged(TransactionType.credit),
          ),
        ],
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  const _ToggleOption({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.muted(color) : Colors.transparent,
            borderRadius: AppRadius.inputRadius,
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: isSelected ? color : AppColors.textSecondary),
              AppSpacing.hGapSm,
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isSelected ? color : AppColors.textSecondary,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}