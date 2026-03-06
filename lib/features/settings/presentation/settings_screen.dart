import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/settings/month_start_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../accounts/presentation/accounts_screen.dart';
import '../../categories/presentation/categories_screen.dart';
import '../../export/export_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
              child: Text('Settings', style: AppTextStyles.headingMedium),
            ),
            AppSpacing.gapX2l,
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2l),
                children: [
                  _SectionLabel('Manage'),
                  _SettingsTile(
                    icon: HugeIcons.strokeRoundedBank,
                    label: 'Accounts',
                    subtitle: 'Add or edit your bank and mobile money accounts',
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const AccountsScreen())),
                  ),
                  _SettingsTile(
                    icon: HugeIcons.strokeRoundedTag01,
                    label: 'Categories',
                    subtitle: 'Create and edit income & expense categories',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CategoriesScreen()),
                    ),
                  ),
                  _SettingsTile(
                    icon: HugeIcons.strokeRoundedFileExport,
                    label: 'Export Transactions',
                    subtitle: 'Download as CSV or PDF',
                    onTap: () => showModalBottomSheet(
                      context: context,
                      backgroundColor: AppColors.surface,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.sheetRadius),
                      builder: (_) => const ExportSheet(),
                    ),
                  ),
                  AppSpacing.gapX2l,
                  _SectionLabel('Preferences'),
                  const _MonthStartTile(),
                  AppSpacing.gapX2l,
                  _SectionLabel('Support'),
                  _SettingsTile(
                    icon: HugeIcons.strokeRoundedShield01,
                    label: 'Privacy Policy',
                    subtitle: 'How we handle your data',
                    onTap: () => launchUrl(
                      Uri.parse('https://portfolio-psi-two-g5lh7od6z0.vercel.app/transactly/privacy'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  _SettingsTile(
                    icon: HugeIcons.strokeRoundedMail01,
                    label: 'Contact & Support',
                    subtitle: 'Get help or send feedback',
                    onTap: () => launchUrl(
                      Uri.parse('https://portfolio-psi-two-g5lh7od6z0.vercel.app/contact'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(label, style: AppTextStyles.labelCaps),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
  });
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: AppColors.primaryMuted,
                borderRadius: AppRadius.inputRadius,
              ),
              child: Icon(icon, size: 18, color: AppColors.primary),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.labelLarge),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(HugeIcons.strokeRoundedArrowRight01,
                size: 16, color: AppColors.textDisabled),
          ],
        ),
      ),
    );
  }
}

// ── Month start day tile ──────────────────────────────────────────────────────

class _MonthStartTile extends ConsumerWidget {
  const _MonthStartTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(monthStartDayProvider);

    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: AppColors.surface,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.sheetRadius),
        builder: (_) => _MonthStartPicker(current: day),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: AppColors.primaryMuted,
                borderRadius: AppRadius.inputRadius,
              ),
              child: const Icon(HugeIcons.strokeRoundedCalendar01,
                  size: 18, color: AppColors.primary),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Calendar Month',
                      style: AppTextStyles.labelLarge),
                  Text(
                    day == 1 ? 'Starts on the 1st' : 'Starts on the ${day}th',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(HugeIcons.strokeRoundedArrowRight01,
                size: 16, color: AppColors.textDisabled),
          ],
        ),
      ),
    );
  }
}

class _MonthStartPicker extends ConsumerStatefulWidget {
  const _MonthStartPicker({required this.current});
  final int current;

  @override
  ConsumerState<_MonthStartPicker> createState() => _MonthStartPickerState();
}

class _MonthStartPickerState extends ConsumerState<_MonthStartPicker> {
  late int _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.current;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.sheetPadding,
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
          Text('Calendar Month', style: AppTextStyles.headingMedium),
          AppSpacing.gapSm,
          Text(
            'Which day does your month start? Set this to your salary date and the "Month" filter will track your spending from payday to payday.',
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textSecondary),
          ),
          AppSpacing.gapX2l,

          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: List.generate(28, (i) {
              final d          = i + 1;
              final isSelected = _selected == d;
              return GestureDetector(
                onTap: () => setState(() => _selected = d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceHigh,
                    borderRadius: AppRadius.inputRadius,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surfaceBorder,
                    ),
                  ),
                  child: Center(
                    child: Text('$d',
                        style: AppTextStyles.labelMedium.copyWith(
                          letterSpacing: 0,
                          color: isSelected
                              ? AppColors.textInverse
                              : AppColors.textPrimary,
                        )),
                  ),
                ),
              );
            }),
          ),
          AppSpacing.gapX3l,

          ElevatedButton(
            onPressed: () {
              ref.read(monthStartDayProvider.notifier).setDay(_selected);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
          AppSpacing.gapMd,
        ],
      ),
    );
  }
}