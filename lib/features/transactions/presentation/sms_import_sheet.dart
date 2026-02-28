import 'package:another_telephony/telephony.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/sms/parsers/sms_import_service.dart';

// ── Import state ──────────────────────────────────────────────────────────────

enum _ImportStage { idle, requesting, scanning, done, error }

class _ImportState {
  const _ImportState({
    this.stage = _ImportStage.idle,
    this.result,
    this.errorMessage,
  });

  final _ImportStage stage;
  final ImportResult? result;
  final String? errorMessage;

  _ImportState copyWith({
    _ImportStage? stage,
    ImportResult? result,
    String? errorMessage,
  }) =>
      _ImportState(
        stage: stage ?? this.stage,
        result: result ?? this.result,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

// ── Sheet entry point ─────────────────────────────────────────────────────────

/// Call this to show the SMS import sheet from anywhere.
Future<void> showSmsImportSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
    builder: (_) => const _SmsImportSheet(),
  );
}

// ── Sheet ─────────────────────────────────────────────────────────────────────

class _SmsImportSheet extends ConsumerStatefulWidget {
  const _SmsImportSheet();

  @override
  ConsumerState<_SmsImportSheet> createState() => _SmsImportSheetState();
}

class _SmsImportSheetState extends ConsumerState<_SmsImportSheet> {
  var _state = const _ImportState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.sheetPadding,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(
          key: ValueKey(_state.stage),
          child: switch (_state.stage) {
            _ImportStage.idle      => _IdleView(onStart: _startImport),
            _ImportStage.requesting => _ProgressView(
                icon: HugeIcons.strokeRoundedSmartPhone01,
                message: 'Requesting permission…',
              ),
            _ImportStage.scanning  => _ProgressView(
                icon: HugeIcons.strokeRoundedMessage01,
                message: 'Scanning your inbox…',
              ),
            _ImportStage.done      => _DoneView(
                result: _state.result!,
                onDismiss: () => Navigator.pop(context),
              ),
            _ImportStage.error     => _ErrorView(
                message: _state.errorMessage ?? 'Something went wrong.',
                onRetry: _startImport,
                onDismiss: () => Navigator.pop(context),
              ),
          },
        ),
      ),
    );
  }

  Future<void> _startImport() async {
    setState(() => _state = _state.copyWith(stage: _ImportStage.requesting));

    // Request SMS permission
    final telephony = Telephony.instance;
    final granted = await telephony.requestPhoneAndSmsPermissions ?? false;

    if (!granted) {
      setState(() => _state = _state.copyWith(
            stage: _ImportStage.error,
            errorMessage:
                'SMS permission was denied. Please enable it in Settings → '
                'Apps → Transactly → Permissions → SMS.',
          ));
      return;
    }

    setState(() => _state = _state.copyWith(stage: _ImportStage.scanning));

    try {
      final service = ref.read(smsImportServiceProvider);
      final result  = await service.importAll();

      setState(() => _state = _state.copyWith(
            stage: _ImportStage.done,
            result: result,
          ));
    } catch (e) {
      setState(() => _state = _state.copyWith(
            stage: _ImportStage.error,
            errorMessage: 'Import failed: ${e.toString()}',
          ));
    }
  }
}

// ── Idle view — intro + start button ─────────────────────────────────────────

class _IdleView extends StatelessWidget {
  const _IdleView({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Handle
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

        // Icon
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.primaryMuted,
            borderRadius: AppRadius.cardRadius,
          ),
          child: const Icon(HugeIcons.strokeRoundedMessage01,
              color: AppColors.primary, size: 26),
        ),
        AppSpacing.gapLg,

        Text('Import from SMS', style: AppTextStyles.headingMedium),
        AppSpacing.gapSm,
        Text(
          'Transactly will scan your SMS inbox and automatically '
          'import transactions from National Bank of Malawi.\n\n'
          'Already-imported messages are skipped — safe to run multiple times.',
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textSecondary),
        ),
        AppSpacing.gapX2l,

        // What we read
        _InfoRow(
          icon: HugeIcons.strokeRoundedCheckmarkCircle01,
          color: AppColors.primary,
          text: 'Messages from 626626 (NBM)',
        ),
        AppSpacing.gapMd,
        _InfoRow(
          icon: HugeIcons.strokeRoundedCheckmarkCircle01,
          color: AppColors.primary,
          text: 'Debit and credit transactions',
        ),
        AppSpacing.gapMd,
        _InfoRow(
          icon: HugeIcons.strokeRoundedCancel01,
          color: AppColors.textDisabled,
          text: 'Nothing is sent to any server',
        ),
        AppSpacing.gapX3l,

        ElevatedButton(
          onPressed: onStart,
          child: const Text('Scan Inbox'),
        ),
        AppSpacing.gapMd,
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        AppSpacing.hGapMd,
        Text(text, style: AppTextStyles.bodyMedium),
      ],
    );
  }
}

// ── Progress view ─────────────────────────────────────────────────────────────

class _ProgressView extends StatelessWidget {
  const _ProgressView({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x4l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primaryMuted,
              borderRadius: AppRadius.cardRadius,
            ),
            child: Icon(icon, color: AppColors.primary, size: 32),
          ),
          AppSpacing.gapX2l,
          const CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2.5,
          ),
          AppSpacing.gapX2l,
          Text(message,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

// ── Done view — results summary ───────────────────────────────────────────────

class _DoneView extends StatelessWidget {
  const _DoneView({required this.result, required this.onDismiss});

  final ImportResult result;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSpacing.gapX2l,
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.primaryMuted,
            borderRadius: AppRadius.cardRadius,
          ),
          child: const Icon(HugeIcons.strokeRoundedCheckmarkCircle01,
              color: AppColors.primary, size: 32),
        ),
        AppSpacing.gapLg,
        Text('Import complete', style: AppTextStyles.headingMedium),
        AppSpacing.gapSm,
        Text(
          result.imported == 0
              ? 'No new transactions found.'
              : '${result.imported} new transaction${result.imported == 1 ? '' : 's'} added.',
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        AppSpacing.gapX2l,

        // Stats row
        Row(
          children: [
            Expanded(
              child: _StatBadge(
                label: 'Imported',
                value: '${result.imported}',
                color: AppColors.primary,
              ),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: _StatBadge(
                label: 'Skipped',
                value: '${result.skipped}',
                color: AppColors.textSecondary,
              ),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: _StatBadge(
                label: 'Unread',
                value: '${result.failed}',
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ),
        AppSpacing.gapX3l,

        ElevatedButton(
          onPressed: onDismiss,
          child: const Text('Done'),
        ),
        AppSpacing.gapMd,
      ],
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.lg, horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Text(value,
              style: AppTextStyles.amountSmall.copyWith(color: color)),
          AppSpacing.gapXs,
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSpacing.gapX2l,
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.expenseMuted,
            borderRadius: AppRadius.cardRadius,
          ),
          child: const Icon(HugeIcons.strokeRoundedAlert01,
              color: AppColors.expense, size: 32),
        ),
        AppSpacing.gapLg,
        Text('Import failed', style: AppTextStyles.headingMedium),
        AppSpacing.gapSm,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            message,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ),
        AppSpacing.gapX3l,
        ElevatedButton(
          onPressed: onRetry,
          child: const Text('Try Again'),
        ),
        AppSpacing.gapMd,
        OutlinedButton(
          onPressed: onDismiss,
          child: const Text('Cancel'),
        ),
        AppSpacing.gapMd,
      ],
    );
  }
}