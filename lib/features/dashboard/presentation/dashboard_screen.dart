import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../core/settings/month_start_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_provider.dart';
import '../../budgets/domain/budget.dart';
import '../../budgets/presentation/budgets_provider.dart';
import '../../categories/presentation/categories_provider.dart';
import '../../onboarding/presentation/onboarding_notifier.dart';
import '../../transactions/presentation/add_transaction_sheet.dart';
import '../../transactions/presentation/edit_transaction_sheet.dart';
import '../../transactions/presentation/split_transaction_sheet.dart';
import '../../transactions/presentation/sms_import_sheet.dart';
import '../../transactions/domain/i_transactions_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_provider.dart';

// ── Period state ──────────────────────────────────────────────────────────────

final _selectedPeriodProvider = StateProvider<InsightsPeriod>(
  (ref) => InsightsPeriod.month,
);

// ── Dashboard Screen ──────────────────────────────────────────────────────────

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: _AddTransactionFab(),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            ref.invalidate(recentTransactionsProvider);
            ref.invalidate(activeBudgetStatusesProvider);
          },
          child: CustomScrollView(
            slivers: [
              // ── Logo header ───────────────────────────────────────────────
              const SliverToBoxAdapter(child: _TopBar()),

              // ── Greeting ──────────────────────────────────────────────────
              const SliverToBoxAdapter(child: _Greeting()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.x2l)),

              // ── Period selector ───────────────────────────────────────────
              const SliverToBoxAdapter(child: _PeriodSelector()),

              // ── Hero card ─────────────────────────────────────────────────
              const SliverToBoxAdapter(child: _HeroCard()),

              // ── Budget snapshot ───────────────────────────────────────────
              const SliverToBoxAdapter(child: _BudgetSnapshot()),

              // ── Recent transactions ───────────────────────────────────────
              const SliverToBoxAdapter(child: _RecentTransactions()),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Top Bar — logo + action icons ─────────────────────────────────────────────

class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(activeAccountStreamProvider).value;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
      child: Row(
        children: [
          // Logo mark + wordmark
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/images/logo.svg',
                width: 28,
                height: 28,
              ),
              AppSpacing.hGapSm,
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Trans',
                      style: AppTextStyles.headingMedium,
                    ),
                    TextSpan(
                      text: 'actly',
                      style: AppTextStyles.headingMedium
                          .copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Spacer(),

          // Account chip
          if (account != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.chipRadius,
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    account.accountType == AccountType.mobileMoney
                        ? AppIcons.mobileMoney
                        : AppIcons.bankAccount,
                    size: 13,
                    color: AppColors.textSecondary,
                  ),
                  AppSpacing.hGapXs,
                  Text(account.name, style: AppTextStyles.bodySmall),
                ],
              ),
            ),

          AppSpacing.hGapSm,
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.inputRadius,
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Icon(icon, size: 17, color: AppColors.textSecondary),
      ),
    );
  }
}

// ── Greeting ──────────────────────────────────────────────────────────────────

class _Greeting extends ConsumerWidget {
  const _Greeting();

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(userNameProvider).valueOrNull ?? '';
    final first = name.isNotEmpty ? name.split(' ').first : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.x2l, AppSpacing.x2l, AppSpacing.x2l, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$_greeting${first.isNotEmpty ? ', $first' : ''}',
            style: AppTextStyles.headingLarge,
          ),
        ],
      ),
    );
  }
}

// ── Period Selector ───────────────────────────────────────────────────────────

class _PeriodSelector extends ConsumerWidget {
  const _PeriodSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected      = ref.watch(_selectedPeriodProvider);
    final monthStartDay = ref.watch(monthStartDayProvider);
    final now           = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 36,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.x2l, 0, AppSpacing.x2l, 0),
            scrollDirection: Axis.horizontal,
            children: InsightsPeriod.values.map((period) {
              final isSelected = period == selected;
              return GestureDetector(
                onTap: () =>
                    ref.read(_selectedPeriodProvider.notifier).state = period,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: AppSpacing.sm),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surface,
                    borderRadius: AppRadius.chipRadius,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surfaceBorder,
                    ),
                  ),
                  child: Text(
                    period.label,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: isSelected
                          ? AppColors.textInverse
                          : AppColors.textSecondary,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.x2l, AppSpacing.sm, AppSpacing.x2l, 0),
          child: Text(
            selected.dateRangeLabel(now, monthStartDay: monthStartDay),
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textDisabled),
          ),
        ),
      ],
    );
  }
}

// ── Hero Card — income vs expenses only, no balance ───────────────────────────

class _HeroCard extends ConsumerWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period        = ref.watch(_selectedPeriodProvider);
    final monthStartDay = ref.watch(monthStartDayProvider);
    final txAsync       = ref.watch(transactionsStreamProvider);

    final now  = DateTime.now();
    final from = period.startDate(now, monthStartDay: monthStartDay) ?? DateTime(2000);

    final transactions = txAsync.valueOrNull
            ?.where((tx) => !tx.transactionDate.isBefore(from))
            .toList() ??
        [];

    double income   = 0;
    double expenses = 0;
    for (final tx in transactions) {
      if (tx.transactionType == TransactionType.credit) {
        income += tx.amount;
      } else {
        expenses += tx.amount;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.x2l),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: _StatColumn(
                label: 'Money In',
                amount: income,
                color: AppColors.income,
                icon: AppIcons.moneyIn,
              ),
            ),
            Container(width: 1, height: 64, color: AppColors.surfaceBorder),
            Expanded(
              child: _StatColumn(
                label: 'Money Out',
                amount: expenses,
                color: AppColors.expense,
                icon: AppIcons.moneyOut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.muted(color),
                  borderRadius: AppRadius.inputRadius,
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              AppSpacing.hGapSm,
              Text(label, style: AppTextStyles.bodySmall),
            ],
          ),
          AppSpacing.gapMd,
          Text(
            AppFormatters.currencyShort(amount),
            style: AppTextStyles.labelLarge.copyWith(
              color: color,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Budget Snapshot ───────────────────────────────────────────────────────────

class _BudgetSnapshot extends ConsumerWidget {
  const _BudgetSnapshot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(activeBudgetStatusesProvider);

    return budgetsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (statuses) {
        if (statuses.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.x2l, AppSpacing.x2l, AppSpacing.x2l, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BUDGETS', style: AppTextStyles.labelCaps),
              AppSpacing.gapMd,
              ...statuses.take(3).map((s) => _BudgetRow(status: s)),
            ],
          ),
        );
      },
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.status});
  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final color    = AppColors.fromHex(status.categoryColorHex);
    final pct      = status.percentUsed;
    final barColor = pct >= 1.0
        ? AppColors.expense
        : pct >= 0.9
            ? AppColors.warning
            : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.muted(color),
              borderRadius: AppRadius.inputRadius,
            ),
            child: Icon(AppIcons.get(status.categoryIconName),
                size: 17, color: color),
          ),
          AppSpacing.hGapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(status.categoryName, style: AppTextStyles.labelLarge),
                    Text(
                      '${AppFormatters.currencyShort(status.spent)} / '
                      '${AppFormatters.currencyShort(status.budget.amount)}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
                AppSpacing.gapSm,
                ClipRRect(
                  borderRadius: AppRadius.chipRadius,
                  child: LinearProgressIndicator(
                    value: pct.clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: AppColors.surfaceBorder,
                    valueColor: AlwaysStoppedAnimation(barColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Recent Transactions ───────────────────────────────────────────────────────

class _RecentTransactions extends ConsumerWidget {
  const _RecentTransactions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync = ref.watch(recentTransactionsProvider(limit: 5));

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.x2l, AppSpacing.x2l, AppSpacing.x2l, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('RECENT', style: AppTextStyles.labelCaps),
              GestureDetector(
                onTap: () => showSmsImportSheet(context),
                child: Row(
                  children: [
                    Icon(HugeIcons.strokeRoundedRefresh,
                        size: 13, color: AppColors.primary),
                    AppSpacing.hGapXs,
                    Text('Refresh',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.primary)),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapMd,
          recentAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.x2l),
                child: CircularProgressIndicator(
                    color: AppColors.primary, strokeWidth: 2),
              ),
            ),
            error: (_, __) => Text('Could not load transactions',
                style: AppTextStyles.bodySmall),
            data: (txs) => txs.isEmpty
                ? _EmptyTransactions()
                : Column(
                    children:
                        txs.map((tx) => _TransactionRow(transaction: tx)).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.x3l, horizontal: AppSpacing.x2l),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Icon(HugeIcons.strokeRoundedMessage01,
              size: 36, color: AppColors.textDisabled),
          AppSpacing.gapMd,
          Text('No transactions yet',
              style: AppTextStyles.labelLarge
                  .copyWith(color: AppColors.textSecondary)),
          AppSpacing.gapSm,
          Text('Tap the + button to add one manually,\nor import from SMS.',
              style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _TransactionRow extends ConsumerWidget {
  const _TransactionRow({required this.transaction});
  final Transaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCredit  = transaction.transactionType == TransactionType.credit;
    final color     = isCredit ? AppColors.income : AppColors.expense;
    final cats      = ref.watch(categoriesStreamProvider).valueOrNull ?? [];
    final cat       = transaction.categoryId != null
        ? cats.where((c) => c.id == transaction.categoryId).firstOrNull
        : null;
    final iconColor = cat != null ? AppColors.fromHex(cat.colorHex) : color;

    return GestureDetector(
      onTap: () => showEditTransactionSheet(context, transaction),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                  color: AppColors.muted(iconColor),
                  borderRadius: AppRadius.inputRadius),
              child: Icon(
                cat != null
                    ? AppIcons.get(cat.iconName)
                    : isCredit ? AppIcons.moneyIn : AppIcons.moneyOut,
                size: 19, color: iconColor,
              ),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaction.description,
                      style: AppTextStyles.labelLarge,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  AppSpacing.gapXs,
                  Text(AppFormatters.smartDate(transaction.transactionDate),
                      style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isCredit ? '+' : '-'}${AppFormatters.currencyShort(transaction.amount)}',
                  style: AppTextStyles.bodyMedium.copyWith(
                      color: color, fontWeight: FontWeight.w600),
                ),
                AppSpacing.gapXs,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!transaction.isSplitChild)
                      GestureDetector(
                        onTap: () => showSplitTransactionSheet(context, transaction),
                        behavior: HitTestBehavior.opaque,
                        child: Text('split',
                            style: AppTextStyles.bodySmall.copyWith(
                                fontSize: 9, color: AppColors.textDisabled)),
                      )
                    else
                      Text('split',
                          style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 9, color: AppColors.textDisabled)),
                    if (transaction.source == TransactionSource.manual) ...[
                      AppSpacing.hGapSm,
                      GestureDetector(
                        onTap: () => _confirmDelete(context, ref),
                        behavior: HitTestBehavior.opaque,
                        child: const Icon(HugeIcons.strokeRoundedDelete01,
                            size: 11, color: AppColors.expense),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        title: Text('Delete transaction?', style: AppTextStyles.labelLarge),
        content: Text(
          '"${transaction.description}" will be permanently removed.',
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
                  .read(transactionsNotifierProvider.notifier)
                  .deleteTransaction(transaction.id);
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

// ── FAB — manual transaction entry ───────────────────────────────────────────

class _AddTransactionFab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => showAddTransactionSheet(context),
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textInverse,
      elevation: 0,
      child: const Icon(HugeIcons.strokeRoundedPlusSign, size: 24),
    );
  }
}