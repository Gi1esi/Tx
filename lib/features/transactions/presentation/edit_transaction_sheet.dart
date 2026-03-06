import 'package:flutter/material.dart';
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

// ── Entry point ───────────────────────────────────────────────────────────────

Future<void> showEditTransactionSheet(
    BuildContext context, Transaction transaction) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
    builder: (_) => _EditTransactionSheet(transaction: transaction),
  );
}

// ── Sheet ─────────────────────────────────────────────────────────────────────

class _EditTransactionSheet extends ConsumerStatefulWidget {
  const _EditTransactionSheet({required this.transaction});
  final Transaction transaction;

  @override
  ConsumerState<_EditTransactionSheet> createState() =>
      _EditTransactionSheetState();
}

class _EditTransactionSheetState
    extends ConsumerState<_EditTransactionSheet> {
  late final TextEditingController _descController;
  String? _selectedCategoryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _descController =
        TextEditingController(text: widget.transaction.description);
    _selectedCategoryId = widget.transaction.categoryId;
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  bool get _hasChanges =>
      _descController.text.trim() != widget.transaction.description ||
      _selectedCategoryId != widget.transaction.categoryId;

  @override
  Widget build(BuildContext context) {
    final bottomInset  = MediaQuery.of(context).viewInsets.bottom;
    final isCredit     = widget.transaction.transactionType == TransactionType.credit;
    final amountColor  = isCredit ? AppColors.income : AppColors.expense;
    final catsAsync    = ref.watch(categoriesStreamProvider);

    // Filter categories by transaction type
    final cats = (catsAsync.valueOrNull ?? []).where((c) {
      if (isCredit) {
        return c.categoryType == CategoryType.income ||
            c.categoryType == CategoryType.both;
      } else {
        return c.categoryType == CategoryType.expense ||
            c.categoryType == CategoryType.both;
      }
    }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: AppSpacing.sheetPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.surfaceBorder,
                    borderRadius: AppRadius.chipRadius),
              ),
            ),
            AppSpacing.gapX2l,

            // ── Transaction summary (read-only) ───────────────────────────────
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.muted(amountColor),
                    borderRadius: AppRadius.inputRadius,
                  ),
                  child: Icon(
                    isCredit ? AppIcons.moneyIn : AppIcons.moneyOut,
                    size: 20, color: amountColor,
                  ),
                ),
                AppSpacing.hGapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${isCredit ? '+' : '-'}${AppFormatters.currency(widget.transaction.amount)}',
                        style: AppTextStyles.amountMedium
                            .copyWith(color: amountColor),
                      ),
                      Text(
                        AppFormatters.smartDate(widget.transaction.transactionDate),
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                // Source badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: AppRadius.chipRadius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.transaction.source == TransactionSource.sms
                            ? HugeIcons.strokeRoundedMessage01
                            : HugeIcons.strokeRoundedPencilEdit01,
                        size: 11, color: AppColors.textDisabled,
                      ),
                      AppSpacing.hGapXs,
                      Text(
                        widget.transaction.source == TransactionSource.sms
                            ? 'SMS' : 'Manual',
                        style: AppTextStyles.bodySmall
                            .copyWith(fontSize: 10, color: AppColors.textDisabled),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.gapX2l,

            // ── Description ───────────────────────────────────────────────────
            TextField(
              controller: _descController,
              textCapitalization: TextCapitalization.sentences,
              style: AppTextStyles.bodyLarge,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Description',
                prefixIcon: const Icon(HugeIcons.strokeRoundedEdit01),
                suffixIcon: widget.transaction.source == TransactionSource.sms &&
                        _descController.text !=
                            widget.transaction.originalDescription
                    ? GestureDetector(
                        onTap: () => setState(() => _descController.text =
                            widget.transaction.originalDescription),
                        child: const Icon(HugeIcons.strokeRoundedRefresh,
                            size: 16, color: AppColors.textSecondary),
                      )
                    : null,
              ),
            ),

            // Show original SMS description if it differs
            if (widget.transaction.source == TransactionSource.sms &&
                widget.transaction.originalDescription !=
                    widget.transaction.description) ...[
              AppSpacing.gapSm,
              Row(
                children: [
                  const Icon(HugeIcons.strokeRoundedInformationCircle,
                      size: 13, color: AppColors.textDisabled),
                  AppSpacing.hGapXs,
                  Expanded(
                    child: Text(
                      'Original: ${widget.transaction.originalDescription}',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textDisabled),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            AppSpacing.gapX2l,

            // ── Category ──────────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Category', style: AppTextStyles.labelCaps),
                if (_selectedCategoryId != null)
                  GestureDetector(
                    onTap: () =>
                        setState(() => _selectedCategoryId = null),
                    child: Text('Remove',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.expense)),
                  ),
              ],
            ),
            AppSpacing.gapMd,

            if (cats.isEmpty)
              Text('No categories available',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textDisabled))
            else
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: cats.length,
                  separatorBuilder: (_, __) => AppSpacing.hGapSm,
                  itemBuilder: (_, i) {
                    final cat        = cats[i];
                    final isSelected = _selectedCategoryId == cat.id;
                    final color      = AppColors.fromHex(cat.colorHex);
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedCategoryId =
                            isSelected ? null : cat.id;
                      }),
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
                            Icon(AppIcons.get(cat.iconName),
                                size: 22,
                                color: isSelected
                                    ? color
                                    : AppColors.textSecondary),
                            AppSpacing.gapXs,
                            Text(
                              cat.name,
                              style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 9,
                                  color: isSelected
                                      ? color
                                      : AppColors.textSecondary),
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
              ),
            AppSpacing.gapX3l,

            // ── Save ──────────────────────────────────────────────────────────
            ElevatedButton(
              onPressed: _saving || !_hasChanges ? null : _save,
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: AppColors.surfaceHigh,
                disabledForegroundColor: AppColors.textDisabled,
              ),
              child: _saving
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Save Changes'),
            ),
            AppSpacing.gapMd,
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final updated = widget.transaction.copyWith(
      description:  _descController.text.trim(),
      categoryId:   _selectedCategoryId,
    );
    await ref
        .read(transactionsNotifierProvider.notifier)
        .updateTransaction(updated);
    if (mounted) Navigator.pop(context);
  }
}