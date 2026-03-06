import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../categories/domain/category.dart';
import '../../categories/presentation/categories_provider.dart';
import '../domain/budget.dart';
import '../presentation/budgets_provider.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusesAsync = ref.watch(activeBudgetStatusesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBudgetSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        elevation: 0,
        child: const Icon(HugeIcons.strokeRoundedPlusSign, size: 24),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
              child: Text('Budgets', style: AppTextStyles.headingMedium),
            ),
            AppSpacing.gapX2l,
            Expanded(
              child: statusesAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 2),
                ),
                error: (_, __) => Center(
                  child: Text('Could not load budgets',
                      style: AppTextStyles.bodyMedium),
                ),
                data: (statuses) {
                  if (statuses.isEmpty) return const _EmptyState();
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.x2l, 0, AppSpacing.x2l, 100),
                    itemCount: statuses.length,
                    itemBuilder: (_, i) => _BudgetCard(status: statuses[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetCard extends ConsumerWidget {
  const _BudgetCard({required this.status});
  final BudgetStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color    = AppColors.fromHex(status.categoryColorHex);
    final pct      = status.percentUsed.clamp(0.0, 1.0);
    final isOver   = status.isOverBudget;
    final daysLeft = status.budget.endDate.difference(DateTime.now()).inDays;

    final barColor = isOver
        ? AppColors.expense
        : pct >= 0.9
            ? AppColors.warning
            : AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.x2l),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(
          color: isOver
              ? AppColors.expense.withValues(alpha: 0.4)
              : AppColors.surfaceBorder,
          width: isOver ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: AppColors.muted(color),
                    borderRadius: AppRadius.inputRadius),
                child: Icon(AppIcons.get(status.categoryIconName),
                    size: 18, color: color),
              ),
              AppSpacing.hGapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(status.categoryName, style: AppTextStyles.labelLarge),
                    Text(
                      '${AppFormatters.dateShort(status.budget.startDate)} – '
                      '${AppFormatters.dateShort(status.budget.endDate)}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: daysLeft <= 3
                      ? AppColors.expenseMuted
                      : AppColors.surfaceHigh,
                  borderRadius: AppRadius.chipRadius,
                ),
                child: Text(
                  daysLeft <= 0
                      ? 'Ended'
                      : '$daysLeft day${daysLeft == 1 ? '' : 's'} left',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: daysLeft <= 3
                        ? AppColors.expense
                        : AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ),
              AppSpacing.hGapSm,
              GestureDetector(
                onTap: () => _confirmDelete(context, ref),
                child: const Icon(HugeIcons.strokeRoundedDelete01,
                    size: 18, color: AppColors.textDisabled),
              ),
            ],
          ),
          AppSpacing.gapX2l,
          ClipRRect(
            borderRadius: AppRadius.chipRadius,
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              backgroundColor: AppColors.surfaceBorder,
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),
          AppSpacing.gapMd,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Text(AppFormatters.currencyShort(status.spent),
                    style: AppTextStyles.amountSmall.copyWith(color: barColor)),
                Text(' spent', style: AppTextStyles.bodySmall),
              ]),
              Text(
                '${(pct * 100).toStringAsFixed(0)}% of '
                '${AppFormatters.currencyShort(status.budget.amount)}',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          if (isOver) ...[
            AppSpacing.gapMd,
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.expenseMuted,
                borderRadius: AppRadius.inputRadius,
              ),
              child: Row(children: [
                const Icon(HugeIcons.strokeRoundedAlert01,
                    size: 14, color: AppColors.expense),
                AppSpacing.hGapSm,
                Text(
                  'Over budget by '
                  '${AppFormatters.currencyShort(status.spent - status.budget.amount)}',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.expense),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete budget?', style: AppTextStyles.headingSmall),
        content: Text(
          'This will remove the ${status.categoryName} budget. '
          'Your transactions won\'t be affected.',
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete',
                style: TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(budgetsNotifierProvider.notifier)
          .deleteBudget(status.budget.id);
    }
  }
}

Future<void> _showAddBudgetSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
    builder: (_) => const _AddBudgetSheet(),
  );
}

class _AddBudgetSheet extends ConsumerStatefulWidget {
  const _AddBudgetSheet();

  @override
  ConsumerState<_AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends ConsumerState<_AddBudgetSheet> {
  final _amountController = TextEditingController();
  final _today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  Category? _category;
  late DateTime _startDate;
  late DateTime _endDate;
  bool      _saving    = false;
  String?   _amountError;
  String?   _categoryError;

  @override
  void initState() {
    super.initState();
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    _startDate = today;
    _endDate   = DateTime(today.year, today.month + 1, today.day);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final catsAsync   = ref.watch(expenseCategoriesStreamProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: AppSpacing.sheetPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.surfaceBorder,
                    borderRadius: AppRadius.chipRadius))),
            AppSpacing.gapX2l,
            Text('New Budget', style: AppTextStyles.headingMedium),
            AppSpacing.gapX2l,

            Text('Category', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,
            catsAsync.when(
              loading: () => const SizedBox(height: 72),
              error:   (_, __) => const SizedBox.shrink(),
              data: (cats) => SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: cats.length,
                  separatorBuilder: (_, __) => AppSpacing.hGapSm,
                  itemBuilder: (_, i) {
                    final cat        = cats[i];
                    final isSelected = _category?.id == cat.id;
                    final color      = AppColors.fromHex(cat.colorHex);
                    return GestureDetector(
                      onTap: () => setState(() {
                        _category = isSelected ? null : cat;
                        _categoryError = null;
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
                            color: isSelected ? color : AppColors.surfaceBorder,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(AppIcons.get(cat.iconName), size: 22,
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
            ),
            if (_categoryError != null) ...[
              AppSpacing.gapXs,
              Text(_categoryError!,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.expense)),
            ],
            AppSpacing.gapLg,

            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: AppTextStyles.bodyLarge,
              onChanged: (_) => setState(() => _amountError = null),
              decoration: InputDecoration(
                labelText: 'Budget Limit (MWK)',
                hintText: 'e.g. 150,000',
                errorText: _amountError,
                prefixIcon: const Icon(HugeIcons.strokeRoundedTarget01),
              ),
            ),
            AppSpacing.gapLg,

            Text('Period', style: AppTextStyles.labelCaps),
            AppSpacing.gapMd,
            Row(children: [
              Expanded(child: _DateTile(
                label: 'Start',
                date: _startDate,
                firstDate: _today,
                lastDate: DateTime(2030),
                onPick: (d) {
                  if (d == null) return;
                  setState(() {
                    _startDate = d;
                    // push end date forward if needed
                    if (_endDate.isBefore(d.add(const Duration(days: 1)))) {
                      _endDate = d.add(const Duration(days: 1));
                    }
                  });
                },
              )),
              AppSpacing.hGapMd,
              Expanded(child: _DateTile(
                label: 'End',
                date: _endDate,
                firstDate: _startDate.add(const Duration(days: 1)),
                lastDate: DateTime(2030),
                onPick: (d) { if (d != null) setState(() => _endDate = d); },
              )),
            ]),
            AppSpacing.gapX3l,

            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Create Budget'),
            ),
            AppSpacing.gapMd,
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    bool valid = true;
    if (_category == null) {
      setState(() => _categoryError = 'Pick a category');
      valid = false;
    }
    final rawAmount = _amountController.text.trim().replaceAll(',', '');
    final amount    = double.tryParse(rawAmount);
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'Enter a valid amount');
      valid = false;
    }
    if (!valid) return;
    if (!_endDate.isAfter(_startDate)) {
      setState(() => _amountError = 'End date must be after start date');
      return;
    }

    setState(() => _saving = true);

    try {
      final budget = Budget(
        id: const Uuid().v4(),
        categoryId: _category!.id,
        amount: amount!,
        startDate: _startDate,
        endDate: _endDate,
        firedThresholds: '',
        createdAt: DateTime.now(),
      );

      final success =
          await ref.read(budgetsNotifierProvider.notifier).addBudget(budget);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Budget created for ${_category!.name}',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textInverse),
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        setState(() {
          _saving       = false;
          _categoryError = 'This category already has an active budget.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving      = false;
        _amountError = 'Error: ${e.toString()}';
      });
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x3l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(HugeIcons.strokeRoundedTarget01,
                size: 48, color: AppColors.textDisabled),
            AppSpacing.gapLg,
            Text('No budgets yet',
                style: AppTextStyles.headingSmall
                    .copyWith(color: AppColors.textSecondary)),
            AppSpacing.gapSm,
            Text('Tap + to create your first budget\nand start tracking your spending.',
                style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.date,
    required this.onPick,
    this.firstDate,
    this.lastDate,
  });
  final String   label;
  final DateTime date;
  final ValueChanged<DateTime?> onPick;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: firstDate ?? DateTime(2020),
          lastDate: lastDate ?? DateTime(2030),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppColors.primary,
                surface: AppColors.surface,
                onSurface: AppColors.textPrimary,
              ),
            ),
            child: child!,
          ),
        );
        onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: AppRadius.inputRadius,
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(children: [
          const Icon(HugeIcons.strokeRoundedCalendar01,
              size: 15, color: AppColors.textSecondary),
          AppSpacing.hGapSm,
          Expanded(child: Text(
            AppFormatters.dateShort(date),
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
          )),
        ]),
      ),
    );
  }
}