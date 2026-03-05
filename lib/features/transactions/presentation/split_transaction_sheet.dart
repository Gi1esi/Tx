import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../categories/domain/category.dart';
import '../../categories/presentation/categories_provider.dart';
import '../domain/transaction.dart';
import '../presentation/transactions_provider.dart';

Future<void> showSplitTransactionSheet(
    BuildContext context, Transaction transaction) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
    builder: (_) => _SplitTransactionSheet(transaction: transaction),
  );
}

class _SplitTransactionSheet extends ConsumerStatefulWidget {
  const _SplitTransactionSheet({required this.transaction});
  final Transaction transaction;

  @override
  ConsumerState<_SplitTransactionSheet> createState() =>
      _SplitTransactionSheetState();
}

class _SplitTransactionSheetState
    extends ConsumerState<_SplitTransactionSheet> {
  final _amountController = TextEditingController();
  final _descController   = TextEditingController();
  String? _categoryId;
  bool    _saving     = false;
  String? _amountError;

  double get _total   => widget.transaction.amount;
  double get _split   => double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;
  double get _remain  => _total - _split;
  bool   get _isCredit => widget.transaction.transactionType == TransactionType.credit;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(() => setState(() => _amountError = null));
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset  = MediaQuery.of(context).viewInsets.bottom;
    final amountColor  = _isCredit ? AppColors.income : AppColors.expense;
    final splitFrac    = (_split / _total).clamp(0.0, 1.0);
    final cats         = (ref.watch(categoriesStreamProvider).valueOrNull ?? [])
        .where((c) => _isCredit
            ? c.categoryType == CategoryType.income || c.categoryType == CategoryType.both
            : c.categoryType == CategoryType.expense || c.categoryType == CategoryType.both)
        .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: AppSpacing.sheetPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.surfaceBorder,
                    borderRadius: AppRadius.chipRadius))),
            AppSpacing.gapX2l,

            Text('Split Transaction', style: AppTextStyles.headingMedium),
            AppSpacing.gapX2l,

            // ── Original amount ───────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Original', style: AppTextStyles.labelCaps),
                Text(AppFormatters.currency(_total),
                    style: AppTextStyles.amountSmall.copyWith(color: amountColor)),
              ],
            ),
            AppSpacing.gapMd,

            // ── Split bar ─────────────────────────────────────────────────────
            ClipRRect(
              borderRadius: AppRadius.chipRadius,
              child: Row(children: [
                Flexible(
                  flex: (splitFrac * 1000).round().clamp(1, 999),
                  child: Container(height: 8, color: amountColor),
                ),
                Flexible(
                  flex: ((1 - splitFrac) * 1000).round().clamp(1, 999),
                  child: Container(height: 8, color: AppColors.surfaceBorder),
                ),
              ]),
            ),
            AppSpacing.gapSm,

            // ── Labels under bar ──────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _split > 0
                      ? AppFormatters.currencyShort(_split)
                      : 'New split',
                  style: AppTextStyles.bodySmall.copyWith(color: amountColor),
                ),
                Text(
                  _remain >= 0
                      ? '${AppFormatters.currencyShort(_remain)} remains'
                      : 'Over by ${AppFormatters.currencyShort(_remain.abs())}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: _remain < 0 ? AppColors.expense : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            AppSpacing.gapX2l,

            // ── New transaction amount ────────────────────────────────────────
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              autofocus: true,
              style: AppTextStyles.amountMedium.copyWith(color: amountColor),
              decoration: InputDecoration(
                labelText: 'Split amount (MWK)',
                errorText: _amountError,
                prefixIcon: Icon(
                    _isCredit ? AppIcons.moneyIn : AppIcons.moneyOut,
                    color: amountColor),
                suffixIcon: GestureDetector(
                  onTap: () => setState(() =>
                      _amountController.text = (_total / 2).toStringAsFixed(2)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('½',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.primary)),
                  ),
                ),
              ),
            ),
            AppSpacing.gapLg,

            // ── Description ───────────────────────────────────────────────────
            TextField(
              controller: _descController,
              textCapitalization: TextCapitalization.sentences,
              style: AppTextStyles.bodyLarge,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(HugeIcons.strokeRoundedEdit01),
              ),
            ),
            AppSpacing.gapLg,

            // ── Category ──────────────────────────────────────────────────────
            Text('Category', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,
            if (cats.isNotEmpty)
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: cats.length,
                  separatorBuilder: (_, __) => AppSpacing.hGapSm,
                  itemBuilder: (_, i) {
                    final cat        = cats[i];
                    final isSelected = _categoryId == cat.id;
                    final color      = AppColors.fromHex(cat.colorHex);
                    return GestureDetector(
                      onTap: () => setState(() =>
                          _categoryId = isSelected ? null : cat.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 58,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.muted(color)
                              : AppColors.surfaceHigh,
                          borderRadius: AppRadius.cardRadius,
                          border: Border.all(
                            color: isSelected ? color : AppColors.surfaceBorder,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(AppIcons.get(cat.iconName), size: 19,
                                color: isSelected ? color : AppColors.textSecondary),
                            AppSpacing.gapXs,
                            Text(cat.name,
                                style: AppTextStyles.bodySmall.copyWith(
                                    fontSize: 9,
                                    color: isSelected ? color : AppColors.textSecondary),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            AppSpacing.gapX3l,

            // ── Save ──────────────────────────────────────────────────────────
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Split Transaction'),
            ),
            AppSpacing.gapMd,
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_split <= 0) {
      setState(() => _amountError = 'Enter a split amount');
      return;
    }
    if (_split >= _total) {
      setState(() => _amountError = 'Must be less than ${AppFormatters.currency(_total)}');
      return;
    }
    final desc = _descController.text.trim();
    if (desc.isEmpty) {
      setState(() => _amountError = 'Add a description');
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(transactionsNotifierProvider.notifier).splitTransaction(
            parentId:         widget.transaction.id,
            splitAmount:      _split,
            splitDescription: desc,
            splitCategoryId:  _categoryId,
          );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            'Split: ${AppFormatters.currencyShort(_split)} + '
            '${AppFormatters.currencyShort(_remain)}',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textInverse),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ));
      }
    } catch (e) {
      if (mounted) setState(() { _saving = false; _amountError = e.toString(); });
    }
  }
}