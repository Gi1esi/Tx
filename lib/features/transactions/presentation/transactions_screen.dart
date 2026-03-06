import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../categories/presentation/categories_provider.dart';
import '../domain/transaction.dart';
import '../presentation/add_transaction_sheet.dart';
import '../presentation/edit_transaction_sheet.dart';
import '../presentation/split_transaction_sheet.dart';
import '../presentation/transactions_provider.dart';

// ── Filter state ──────────────────────────────────────────────────────────────

enum _SortOrder { newest, oldest, amountDesc, amountAsc }

class _FilterState {
  const _FilterState({
    this.query = '',
    this.type,
    this.categoryId,
    this.from,
    this.to,
    this.sort = _SortOrder.newest,
  });

  final String query;
  final TransactionType? type;
  final String? categoryId;
  final DateTime? from;
  final DateTime? to;
  final _SortOrder sort;

  bool get hasActiveFilters =>
      type != null || categoryId != null || from != null || to != null;

  _FilterState copyWith({
    String? query,
    TransactionType? Function()? type,
    String? Function()? categoryId,
    DateTime? Function()? from,
    DateTime? Function()? to,
    _SortOrder? sort,
  }) =>
      _FilterState(
        query: query ?? this.query,
        type: type != null ? type() : this.type,
        categoryId: categoryId != null ? categoryId() : this.categoryId,
        from: from != null ? from() : this.from,
        to: to != null ? to() : this.to,
        sort: sort ?? this.sort,
      );

  _FilterState clearFilters() => _FilterState(query: query, sort: sort);
}

// ── Screen ────────────────────────────────────────────────────────────────────

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  var _filter = const _FilterState();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Transaction> _apply(List<Transaction> all) {
    var list = all.where((tx) {
      if (_filter.query.isNotEmpty &&
          !tx.description.toLowerCase().contains(_filter.query.toLowerCase())) {
        return false;
      }
      if (_filter.type != null && tx.transactionType != _filter.type) return false;
      if (_filter.categoryId != null && tx.categoryId != _filter.categoryId) return false;
      if (_filter.from != null && tx.transactionDate.isBefore(_filter.from!)) return false;
      if (_filter.to != null &&
          tx.transactionDate.isAfter(_filter.to!.add(const Duration(days: 1)))) {
        return false;
      }
      return true;
    }).toList();

    switch (_filter.sort) {
      case _SortOrder.newest:
        list.sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
      case _SortOrder.oldest:
        list.sort((a, b) => a.transactionDate.compareTo(b.transactionDate));
      case _SortOrder.amountDesc:
        list.sort((a, b) => b.amount.compareTo(a.amount));
      case _SortOrder.amountAsc:
        list.sort((a, b) => a.amount.compareTo(b.amount));
    }
    return list;
  }

  Map<String, List<Transaction>> _group(List<Transaction> txs) {
    final map = <String, List<Transaction>>{};
    for (final tx in txs) {
      final key = AppFormatters.smartDate(tx.transactionDate, includeTime: false);
      map.putIfAbsent(key, () => []).add(tx);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddTransactionSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        elevation: 0,
        child: const Icon(HugeIcons.strokeRoundedPlusSign, size: 24),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
              child: Row(
                children: [
                  Expanded(child: Text('Transactions', style: AppTextStyles.headingMedium)),
                  _IconBtn(icon: HugeIcons.strokeRoundedSorting01, onTap: _showSortSheet),
                  AppSpacing.hGapSm,
                  _IconBtn(
                    icon: HugeIcons.strokeRoundedFilterHorizontal,
                    badge: _filter.hasActiveFilters,
                    onTap: _showFilterSheet,
                  ),
                ],
              ),
            ),
            AppSpacing.gapMd,

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2l),
              child: TextField(
                controller: _searchController,
                onChanged: (q) => setState(() => _filter = _filter.copyWith(query: q)),
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Search transactions…',
                  prefixIcon: const Icon(HugeIcons.strokeRoundedSearch01, size: 18),
                  suffixIcon: _filter.query.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() => _filter = _filter.copyWith(query: ''));
                          },
                          child: const Icon(HugeIcons.strokeRoundedCancel01, size: 16),
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                ),
              ),
            ),
            AppSpacing.gapMd,

            if (_filter.hasActiveFilters) ...[
              SizedBox(
                height: 32,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2l),
                  scrollDirection: Axis.horizontal,
                  children: [
                    if (_filter.type != null)
                      _ActiveChip(
                        label: _filter.type == TransactionType.debit ? 'Expenses' : 'Income',
                        onRemove: () => setState(() => _filter = _filter.copyWith(type: () => null)),
                      ),
                    if (_filter.categoryId != null)
                      _ActiveChip(
                        label: 'Category',
                        onRemove: () => setState(() => _filter = _filter.copyWith(categoryId: () => null)),
                      ),
                    if (_filter.from != null || _filter.to != null)
                      _ActiveChip(
                        label: 'Date range',
                        onRemove: () => setState(() =>
                            _filter = _filter.copyWith(from: () => null, to: () => null)),
                      ),
                    _ActiveChip(
                      label: 'Clear all',
                      isDestructive: true,
                      onRemove: () => setState(() => _filter = _filter.clearFilters()),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapMd,
            ],

            Expanded(
              child: txAsync.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
                error: (_, __) => Center(
                    child: Text('Could not load transactions', style: AppTextStyles.bodyMedium)),
                data: (all) {
                  final filtered = _apply(all);
                  if (filtered.isEmpty) {
                    return _EmptyState(
                        hasFilters: _filter.hasActiveFilters || _filter.query.isNotEmpty);
                  }
                  final grouped = _group(filtered);
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2l),
                    itemCount: grouped.length,
                    itemBuilder: (_, i) => _DateGroup(
                      dateLabel: grouped.keys.elementAt(i),
                      transactions: grouped.values.elementAt(i),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      builder: (_) => Padding(
        padding: AppSpacing.sheetPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.surfaceBorder, borderRadius: AppRadius.chipRadius))),
            AppSpacing.gapX2l,
            Text('Sort by', style: AppTextStyles.headingSmall),
            AppSpacing.gapLg,
            ..._SortOrder.values.map((s) {
              final label = switch (s) {
                _SortOrder.newest     => 'Newest first',
                _SortOrder.oldest     => 'Oldest first',
                _SortOrder.amountDesc => 'Highest amount',
                _SortOrder.amountAsc  => 'Lowest amount',
              };
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(label, style: AppTextStyles.bodyMedium),
                trailing: _filter.sort == s
                    ? const Icon(HugeIcons.strokeRoundedCheckmarkCircle01,
                        color: AppColors.primary, size: 20)
                    : null,
                onTap: () {
                  setState(() => _filter = _filter.copyWith(sort: s));
                  Navigator.pop(context);
                },
              );
            }),
            AppSpacing.gapMd,
          ],
        ),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      builder: (_) => _FilterSheet(
        current: _filter,
        onApply: (f) => setState(() => _filter = f),
      ),
    );
  }
}

// ── Date group ────────────────────────────────────────────────────────────────

class _DateGroup extends StatelessWidget {
  const _DateGroup({required this.dateLabel, required this.transactions});
  final String dateLabel;
  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    double net = 0;
    for (final tx in transactions) {
      net += tx.transactionType == TransactionType.credit ? tx.amount : -tx.amount;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(dateLabel, style: AppTextStyles.labelCaps),
              Text(
                '${net >= 0 ? '+' : ''}${AppFormatters.currencyShort(net.abs())}',
                style: AppTextStyles.bodySmall.copyWith(
                    color: net >= 0 ? AppColors.income : AppColors.expense),
              ),
            ],
          ),
        ),
        ...transactions.map((tx) => _TransactionTile(transaction: tx)),
        AppSpacing.gapSm,
      ],
    );
  }
}

// ── Transaction tile ──────────────────────────────────────────────────────────

class _TransactionTile extends ConsumerWidget {
  const _TransactionTile({required this.transaction});
  final Transaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      _TileContent(transaction: transaction);
}

class _TileContent extends ConsumerWidget {
  const _TileContent({required this.transaction});
  final Transaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCredit = transaction.transactionType == TransactionType.credit;
    final color    = isCredit ? AppColors.income : AppColors.expense;
    final cats     = ref.watch(categoriesStreamProvider).valueOrNull ?? [];
    final cat      = transaction.categoryId != null
        ? cats.where((c) => c.id == transaction.categoryId).firstOrNull
        : null;
    final iconColor = cat != null ? AppColors.fromHex(cat.colorHex) : color;

    return GestureDetector(
      onTap: () => showEditTransactionSheet(context, transaction),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          children: [
            // Icon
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

            // Description + time + category
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaction.description,
                      style: AppTextStyles.labelLarge,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  AppSpacing.gapXs,
                  Row(children: [
                    Text(AppFormatters.timeOnly(transaction.transactionDate),
                        style: AppTextStyles.bodySmall),
                    Text(' · ', style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textDisabled)),
                    Flexible(
                      child: Text(
                        cat?.name ?? 'Uncategorised',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: cat != null
                              ? AppColors.fromHex(cat.colorHex)
                              : AppColors.textDisabled,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ]),
                ],
              ),
            ),

            // Amount + split + delete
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

// ── Filter sheet ──────────────────────────────────────────────────────────────

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.current, required this.onApply});
  final _FilterState current;
  final ValueChanged<_FilterState> onApply;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late _FilterState _local;

  @override
  void initState() {
    super.initState();
    _local = widget.current;
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesStreamProvider).valueOrNull ?? [];
    return Padding(
      padding: AppSpacing.sheetPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.surfaceBorder, borderRadius: AppRadius.chipRadius))),
          AppSpacing.gapX2l,
          Text('Filter', style: AppTextStyles.headingSmall),
          AppSpacing.gapX2l,

          Text('Type', style: AppTextStyles.labelCaps),
          AppSpacing.gapMd,
          Row(children: [
            _ChoiceChip(label: 'All', selected: _local.type == null,
                onTap: () => setState(() => _local = _local.copyWith(type: () => null))),
            AppSpacing.hGapSm,
            _ChoiceChip(label: 'Expenses', selected: _local.type == TransactionType.debit,
                color: AppColors.expense,
                onTap: () => setState(() => _local = _local.copyWith(type: () => TransactionType.debit))),
            AppSpacing.hGapSm,
            _ChoiceChip(label: 'Income', selected: _local.type == TransactionType.credit,
                color: AppColors.income,
                onTap: () => setState(() => _local = _local.copyWith(type: () => TransactionType.credit))),
          ]),
          AppSpacing.gapX2l,

          Text('Category', style: AppTextStyles.labelCaps),
          AppSpacing.gapMd,
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _ChoiceChip(label: 'All', selected: _local.categoryId == null,
                    onTap: () => setState(() => _local = _local.copyWith(categoryId: () => null))),
                ...cats.map((c) => Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: _ChoiceChip(
                    label: c.name,
                    selected: _local.categoryId == c.id,
                    color: AppColors.fromHex(c.colorHex),
                    onTap: () => setState(() => _local = _local.copyWith(categoryId: () => c.id)),
                  ),
                )),
              ],
            ),
          ),
          AppSpacing.gapX2l,

          Text('Date range', style: AppTextStyles.labelCaps),
          AppSpacing.gapMd,
          Row(children: [
            Expanded(child: _DateTile(label: 'From', date: _local.from,
                onPick: (d) => setState(() => _local = _local.copyWith(from: () => d)))),
            AppSpacing.hGapMd,
            Expanded(child: _DateTile(label: 'To', date: _local.to,
                onPick: (d) => setState(() => _local = _local.copyWith(to: () => d)))),
          ]),
          AppSpacing.gapX3l,

          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () { widget.onApply(_local.clearFilters()); Navigator.pop(context); },
              child: const Text('Clear'),
            )),
            AppSpacing.hGapMd,
            Expanded(child: ElevatedButton(
              onPressed: () { widget.onApply(_local); Navigator.pop(context); },
              child: const Text('Apply'),
            )),
          ]),
          AppSpacing.gapMd,
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasFilters});
  final bool hasFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x3l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(hasFilters ? HugeIcons.strokeRoundedFilterHorizontal
                : HugeIcons.strokeRoundedExchange01,
                size: 48, color: AppColors.textDisabled),
            AppSpacing.gapLg,
            Text(hasFilters ? 'No matching transactions' : 'No transactions yet',
                style: AppTextStyles.headingSmall.copyWith(color: AppColors.textSecondary)),
            AppSpacing.gapSm,
            Text(hasFilters ? 'Try adjusting your filters' : 'Import SMS or tap + to add one',
                style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ── Small reusable widgets ────────────────────────────────────────────────────

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap, this.badge = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: AppColors.surface,
              borderRadius: AppRadius.inputRadius,
              border: Border.all(color: AppColors.surfaceBorder)),
          child: Icon(icon, size: 17, color: AppColors.textSecondary),
        ),
        if (badge)
          Positioned(top: 6, right: 6,
            child: Container(width: 7, height: 7,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))),
      ]),
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onRemove, this.isDestructive = false});
  final String label;
  final VoidCallback onRemove;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.expense : AppColors.primary;
    return GestureDetector(
      onTap: onRemove,
      child: Container(
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.muted(color),
          borderRadius: AppRadius.chipRadius,
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: color)),
          AppSpacing.hGapXs,
          Icon(HugeIcons.strokeRoundedCancel01, size: 12, color: color),
        ]),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({required this.label, required this.selected, required this.onTap, this.color});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.muted(c) : AppColors.surfaceHigh,
          borderRadius: AppRadius.chipRadius,
          border: Border.all(color: selected ? c : AppColors.surfaceBorder, width: selected ? 1.5 : 1),
        ),
        child: Text(label,
            style: AppTextStyles.labelMedium.copyWith(
                color: selected ? c : AppColors.textSecondary, letterSpacing: 0)),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({required this.label, required this.date, required this.onPick});
  final String label;
  final DateTime? date;
  final ValueChanged<DateTime?> onPick;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppColors.primary, surface: AppColors.surface,
                onSurface: AppColors.textPrimary,
              ),
            ),
            child: child!,
          ),
        );
        onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: AppRadius.inputRadius,
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(children: [
          Icon(HugeIcons.strokeRoundedCalendar01, size: 15, color: AppColors.textSecondary),
          AppSpacing.hGapSm,
          Expanded(child: Text(
            date != null ? AppFormatters.dateShort(date!) : label,
            style: AppTextStyles.bodySmall.copyWith(
                color: date != null ? AppColors.textPrimary : AppColors.textSecondary),
          )),
        ]),
      ),
    );
  }
}