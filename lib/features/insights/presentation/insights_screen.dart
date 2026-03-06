import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/month_start_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../accounts/presentation/accounts_provider.dart';
import '../../categories/presentation/categories_provider.dart';
import '../../transactions/domain/i_transactions_repository.dart';
import '../../transactions/presentation/transactions_provider.dart';

// ── Provider for monthly totals ───────────────────────────────────────────────

final _monthlyTotalsProvider = FutureProvider.autoDispose
    .family<Map<String, Map<String, double>>, String>((ref, accountId) {
  final repo = ref.watch(transactionsRepositoryProvider);
  return repo.getMonthlyTotals(accountId: accountId, months: 6);
});

final _insightsPeriodProvider =
    StateProvider<InsightsPeriod>((_) => InsightsPeriod.month);

// ── Screen ────────────────────────────────────────────────────────────────────

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
                child: Text('Insights', style: AppTextStyles.headingMedium),
              ),
            ),
            const SliverToBoxAdapter(child: _PeriodChips()),
            const SliverToBoxAdapter(child: _SummaryCards()),
            const SliverToBoxAdapter(child: _DonutChart()),
            const SliverToBoxAdapter(child: _MonthlyBars()),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

// ── Period chips ──────────────────────────────────────────────────────────────

class _PeriodChips extends ConsumerWidget {
  const _PeriodChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected      = ref.watch(_insightsPeriodProvider);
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
            children: InsightsPeriod.values.map((p) {
              final isSelected = p == selected;
              return GestureDetector(
                onTap: () =>
                    ref.read(_insightsPeriodProvider.notifier).state = p,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: AppSpacing.sm),
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryMuted
                        : AppColors.surface,
                    borderRadius: AppRadius.chipRadius,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surfaceBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Text(p.label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        letterSpacing: 0,
                      )),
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

// ── Summary cards (In + Out only) ─────────────────────────────────────────────

class _SummaryCards extends ConsumerWidget {
  const _SummaryCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period        = ref.watch(_insightsPeriodProvider);
    final monthStartDay = ref.watch(monthStartDayProvider);
    final account       = ref.watch(activeAccountStreamProvider).value;
    final repo          = ref.watch(transactionsRepositoryProvider);
    if (account == null) return const SizedBox.shrink();

    final now  = DateTime.now();
    final from = period.startDate(now, monthStartDay: monthStartDay) ?? DateTime(2000);

    return FutureBuilder<Map<String, double>>(
      future: repo.getTotals(accountId: account.id, from: from, to: now),
      builder: (_, snap) {
        final debit  = snap.data?['debit']  ?? 0;
        final credit = snap.data?['credit'] ?? 0;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.x2l, AppSpacing.x2l, AppSpacing.x2l, 0),
          child: Row(children: [
            Expanded(child: _SummaryCard(
              label: 'Money In',
              amount: credit,
              color: AppColors.income,
              icon: AppIcons.moneyIn,
            )),
            AppSpacing.hGapMd,
            Expanded(child: _SummaryCard(
              label: 'Money Out',
              amount: debit,
              color: AppColors.expense,
              icon: AppIcons.moneyOut,
            )),
          ]),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });
  final String   label;
  final double   amount;
  final Color    color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          AppSpacing.gapSm,
          Text(
            AppFormatters.currencyShort(amount),
            style: AppTextStyles.labelLarge.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.gapXs,
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

// ── Graph 1: Donut chart — by category (spending or income) ─────────────────

class _DonutChart extends ConsumerStatefulWidget {
  const _DonutChart();

  @override
  ConsumerState<_DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends ConsumerState<_DonutChart> {
  bool _showIncome = false;

  @override
  Widget build(BuildContext context) {
    final period        = ref.watch(_insightsPeriodProvider);
    final monthStartDay = ref.watch(monthStartDayProvider);
    final account       = ref.watch(activeAccountStreamProvider).value;
    final repo          = ref.watch(transactionsRepositoryProvider);
    final cats          = ref.watch(categoriesStreamProvider).valueOrNull ?? [];
    if (account == null) return const SizedBox.shrink();

    final now  = DateTime.now();
    final from = period.startDate(now, monthStartDay: monthStartDay) ?? DateTime(2000);

    final future = _showIncome
        ? repo.getIncomeByCategory(accountId: account.id, from: from, to: now)
        : repo.getSpendingByCategory(accountId: account.id, from: from, to: now);

    final accentColor = _showIncome ? AppColors.income : AppColors.expense;
    final emptyLabel  = _showIncome ? 'No income for this period' : 'No expenses for this period';

    return FutureBuilder<Map<String?, double>>(
      future: future,
      builder: (_, snap) {
        final raw   = snap.data ?? {};
        final total = raw.values.fold(0.0, (a, b) => a + b);

        return Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.x2l, AppSpacing.x2l, AppSpacing.x2l, 0),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x2l),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardRadius,
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title + toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('By Category', style: AppTextStyles.labelCaps),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: AppRadius.chipRadius,
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ToggleChip(
                            label: 'Spending',
                            selected: !_showIncome,
                            color: AppColors.expense,
                            onTap: () => setState(() => _showIncome = false),
                          ),
                          _ToggleChip(
                            label: 'Income',
                            selected: _showIncome,
                            color: AppColors.income,
                            onTap: () => setState(() => _showIncome = true),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapX2l,

                if (total == 0) ...[
                  Center(
                    child: Text(emptyLabel,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textDisabled)),
                  ),
                  AppSpacing.gapMd,
                ] else ...[
                  Builder(builder: (_) {
                    final sorted = raw.entries.toList()
                      ..sort((a, b) => b.value.compareTo(a.value));
                    final segments = sorted.map((e) {
                      final cat = cats.where((c) => c.id == e.key).firstOrNull;
                      return _DonutSegment(
                        value: e.value,
                        color: cat != null
                            ? AppColors.fromHex(cat.colorHex)
                            : AppColors.textDisabled,
                        label: cat?.name ?? 'Uncategorised',
                      );
                    }).toList();

                    return Row(
                      children: [
                        SizedBox(
                          width: 120, height: 120,
                          child: CustomPaint(
                            painter: _DonutPainter(
                                segments: segments, total: total),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(AppFormatters.currencyShort(total),
                                      style: AppTextStyles.labelLarge
                                          .copyWith(fontSize: 11, color: accentColor)),
                                  Text('total',
                                      style: AppTextStyles.bodySmall
                                          .copyWith(fontSize: 9)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        AppSpacing.hGapXl,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: segments.take(6).map((s) {
                              final pct = s.value / total * 100;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                child: Row(children: [
                                  Container(
                                    width: 8, height: 8,
                                    decoration: BoxDecoration(
                                        color: s.color, shape: BoxShape.circle),
                                  ),
                                  AppSpacing.hGapSm,
                                  Expanded(
                                    child: Text(s.label,
                                        style: AppTextStyles.bodySmall
                                            .copyWith(fontSize: 10),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                  Text('${pct.toStringAsFixed(0)}%',
                                      style: AppTextStyles.bodySmall
                                          .copyWith(fontSize: 10)),
                                ]),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final String label;
  final bool   selected;
  final Color  color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? AppColors.muted(color) : Colors.transparent,
          borderRadius: AppRadius.chipRadius,
        ),
        child: Text(label,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 10,
              color: selected ? color : AppColors.textDisabled,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            )),
      ),
    );
  }
}

class _DonutSegment {
  const _DonutSegment(
      {required this.value,
      required this.color,
      required this.label});
  final double value;
  final Color  color;
  final String label;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.segments, required this.total});
  final List<_DonutSegment> segments;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    final center    = Offset(size.width / 2, size.height / 2);
    final radius    = math.min(size.width, size.height) / 2;
    final thickness = radius * 0.38;
    var   startAngle = -math.pi / 2;
    const gap        = 0.025;

    for (final seg in segments) {
      final sweep = (seg.value / total) * (math.pi * 2 - gap * segments.length);
      final paint = Paint()
        ..color       = seg.color
        ..style       = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap   = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - thickness / 2),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.total != total;
}

// ── Graph 2: Monthly income vs expense bars ───────────────────────────────────

class _MonthlyBars extends ConsumerWidget {
  const _MonthlyBars();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(activeAccountStreamProvider).value;
    if (account == null) return const SizedBox.shrink();

    final async = ref.watch(_monthlyTotalsProvider(account.id));

    return async.when(
      loading: () => const SizedBox.shrink(),
      error:   (_, __) => const SizedBox.shrink(),
      data: (data) {
        final now = DateTime.now();

        final months = List.generate(6, (i) =>
            DateTime(now.year, now.month - (5 - i), 1));

        final allVals = months.expand((d) {
          final k = '${d.year}-${d.month.toString().padLeft(2, '0')}';
          return [data[k]?['debit'] ?? 0.0, data[k]?['credit'] ?? 0.0];
        }).toList();

        final maxVal = allVals.fold(0.0, (a, b) => a > b ? a : b);
        if (maxVal == 0) return const SizedBox.shrink();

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Monthly Overview', style: AppTextStyles.labelCaps),
                    Row(children: [
                      _Dot(color: AppColors.income,  label: 'In'),
                      AppSpacing.hGapMd,
                      _Dot(color: AppColors.expense, label: 'Out'),
                    ]),
                  ],
                ),
                AppSpacing.gapX2l,

                SizedBox(
                  height: 130,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: months.map((d) {
                      final k = '${d.year}-${d.month.toString().padLeft(2, '0')}';
                      final debit  = data[k]?['debit']  ?? 0.0;
                      final credit = data[k]?['credit'] ?? 0.0;
                      final isCurrent = d.year == now.year && d.month == now.month;
                      const names = [
                        'Jan','Feb','Mar','Apr','May','Jun',
                        'Jul','Aug','Sep','Oct','Nov','Dec'
                      ];
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _BarColumn(value: credit, maxValue: maxVal,
                                    color: AppColors.income,   maxHeight: 100),
                                const SizedBox(width: 3),
                                _BarColumn(value: debit,  maxValue: maxVal,
                                    color: AppColors.expense,  maxHeight: 100),
                              ],
                            ),
                            AppSpacing.gapSm,
                            Text(names[d.month - 1],
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 9,
                                  fontWeight: isCurrent
                                      ? FontWeight.w700 : FontWeight.normal,
                                  color: isCurrent
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                )),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.value,
    required this.maxValue,
    required this.color,
    required this.maxHeight,
  });
  final double value;
  final double maxValue;
  final Color  color;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final h = maxValue > 0
        ? (value / maxValue * maxHeight).clamp(2.0, maxHeight)
        : 2.0;
    return Container(
      width: 12,
      height: h,
      decoration: BoxDecoration(
        color: value > 0 ? color : AppColors.surfaceBorder,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.label});
  final Color  color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          width: 7, height: 7,
          decoration:
              BoxDecoration(color: color, shape: BoxShape.circle)),
      AppSpacing.hGapXs,
      Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 10)),
    ]);
  }
}