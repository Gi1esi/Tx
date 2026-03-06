import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/export/export_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../accounts/presentation/accounts_provider.dart';
import '../transactions/presentation/transactions_provider.dart';

// ── Export preset ─────────────────────────────────────────────────────────────

enum _ExportRange { thisMonth, last3Months, last6Months, thisYear, allTime, custom }

extension _ExportRangeX on _ExportRange {
  String get label => switch (this) {
        _ExportRange.thisMonth   => 'This Month',
        _ExportRange.last3Months => 'Last 3 Months',
        _ExportRange.last6Months => 'Last 6 Months',
        _ExportRange.thisYear    => 'This Year',
        _ExportRange.allTime     => 'All Time',
        _ExportRange.custom      => 'Custom Range',
      };

  DateTime? get from {
    final now = DateTime.now();
    return switch (this) {
      _ExportRange.thisMonth   => DateTime(now.year, now.month, 1),
      _ExportRange.last3Months => DateTime(now.year, now.month - 2, 1),
      _ExportRange.last6Months => DateTime(now.year, now.month - 5, 1),
      _ExportRange.thisYear    => DateTime(now.year, 1, 1),
      _ExportRange.allTime     => null,
      _ExportRange.custom      => null,
    };
  }
}

// ── Export format ─────────────────────────────────────────────────────────────

enum _ExportFormat { csv, pdf }

// ── Sheet ─────────────────────────────────────────────────────────────────────

class ExportSheet extends ConsumerStatefulWidget {
  const ExportSheet({super.key});

  @override
  ConsumerState<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<ExportSheet> {
  _ExportRange  _range  = _ExportRange.thisMonth;
  _ExportFormat _format = _ExportFormat.csv;
  DateTime?     _customFrom;
  DateTime?     _customTo;
  bool          _exporting = false;
  String?       _error;

  DateTime get _effectiveFrom {
    if (_range == _ExportRange.custom) return _customFrom ?? DateTime(2000);
    return _range.from ?? DateTime(2000);
  }

  DateTime get _effectiveTo => DateTime.now();

  Future<void> _pickCustomRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _customFrom != null && _customTo != null
          ? DateTimeRange(start: _customFrom!, end: _customTo!)
          : null,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _customFrom = picked.start;
        _customTo   = picked.end;
      });
    }
  }

  Future<void> _export() async {
    setState(() { _exporting = true; _error = null; });

    try {
      final account = ref.read(activeAccountStreamProvider).value;
      if (account == null) throw Exception('No active account');

      final allTxs = ref.read(transactionsStreamProvider).value ?? [];
      final filtered = allTxs
          .where((tx) =>
              !tx.transactionDate.isBefore(_effectiveFrom) &&
              !tx.transactionDate.isAfter(_effectiveTo))
          .toList()
        ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

      if (filtered.isEmpty) {
        setState(() { _error = 'No transactions found for this period.'; _exporting = false; });
        return;
      }

      final service = ExportService();
      if (_format == _ExportFormat.csv) {
        await service.exportCsv(filtered, account.name);
      } else {
        await service.exportPdf(filtered, account.name);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      if (mounted) setState(() => _exporting = false);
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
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
          Text('Export Transactions', style: AppTextStyles.headingMedium),
          AppSpacing.gapSm,
          Text('Choose a date range and format.',
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textSecondary)),
          AppSpacing.gapX2l,

          // Date range
          Text('Date Range', style: AppTextStyles.labelCaps),
          AppSpacing.gapMd,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _ExportRange.values.map((r) {
              final selected = _range == r;
              return GestureDetector(
                onTap: () async {
                  setState(() => _range = r);
                  if (r == _ExportRange.custom) await _pickCustomRange();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: AppSpacing.chipPadding,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.surfaceHigh,
                    borderRadius: AppRadius.chipRadius,
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : AppColors.surfaceBorder,
                    ),
                  ),
                  child: Text(
                    r == _ExportRange.custom && _customFrom != null
                        ? '${_fmt(_customFrom!)} – ${_fmt(_customTo ?? DateTime.now())}'
                        : r.label,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: selected
                          ? AppColors.textInverse
                          : AppColors.textSecondary,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          AppSpacing.gapX2l,

          // Format
          Text('Format', style: AppTextStyles.labelCaps),
          AppSpacing.gapMd,
          Row(
            children: [
              Expanded(child: _FormatTile(
                icon: HugeIcons.strokeRoundedFileAttachment,
                label: 'CSV',
                subtitle: 'Open in Excel or Sheets',
                selected: _format == _ExportFormat.csv,
                onTap: () => setState(() => _format = _ExportFormat.csv),
              )),
              AppSpacing.hGapMd,
              Expanded(child: _FormatTile(
                icon: HugeIcons.strokeRoundedPdf01,
                label: 'PDF',
                subtitle: 'Print or share report',
                selected: _format == _ExportFormat.pdf,
                onTap: () => setState(() => _format = _ExportFormat.pdf),
              )),
            ],
          ),

          if (_error != null) ...[
            AppSpacing.gapMd,
            Text(_error!,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.expense)),
          ],

          AppSpacing.gapX3l,

          ElevatedButton(
            onPressed: _exporting ? null : _export,
            style: ElevatedButton.styleFrom(
              disabledBackgroundColor: AppColors.surfaceHigh,
              disabledForegroundColor: AppColors.textDisabled,
            ),
            child: _exporting
                ? const SizedBox(
                    height: 20, width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textInverse))
                : const Text('Export'),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year.toString().substring(2)}';
}

// ── Format tile ───────────────────────────────────────────────────────────────

class _FormatTile extends StatelessWidget {
  const _FormatTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String   label;
  final String   subtitle;
  final bool     selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryMuted : AppColors.surfaceHigh,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.surfaceBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                size: 20,
                color: selected ? AppColors.primary : AppColors.textSecondary),
            AppSpacing.gapSm,
            Text(label,
                style: AppTextStyles.labelLarge.copyWith(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                )),
            Text(subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                )),
          ],
        ),
      ),
    );
  }
}