import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:another_telephony/telephony.dart' as another_telephony;

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../features/transactions/data/sms/parsers/sms_import_service.dart';
import '../domain/onboarding_state.dart';
import '../domain/supported_providers.dart';
import 'onboarding_notifier.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Progress bar ───────────────────────────────────────────────
            _ProgressBar(progress: state.progress),

            // ── Step content ───────────────────────────────────────────────
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.08, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOut,
                  )),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: KeyedSubtree(
                  key: ValueKey(state.step),
                  child: switch (state.step) {
                    OnboardingStep.welcome   => const _WelcomeStep(),
                    OnboardingStep.account   => const _AccountStep(),
                    OnboardingStep.bank      => const _BankStep(),
                    OnboardingStep.smsImport => const _SmsImportStep(),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Progress Bar ─────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x2l, AppSpacing.lg, AppSpacing.x2l, 0),
      child: ClipRRect(
        borderRadius: AppRadius.chipRadius,
        child: LinearProgressIndicator(
          value: progress,
          minHeight: 3,
          backgroundColor: AppColors.surfaceBorder,
          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
        ),
      ),
    );
  }
}

// ── Shared step scaffold ──────────────────────────────────────────────────────

class _StepScaffold extends StatelessWidget {
  const _StepScaffold({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.content,
    required this.button,
    this.onBack,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget content;
  final Widget button;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSpacing.gapX3l,

          // Back button
          if (onBack != null)
            GestureDetector(
              onTap: onBack,
              child: const Icon(
                HugeIcons.strokeRoundedArrowLeft01,
                color: AppColors.textSecondary,
                size: 24,
              ),
            ),
          if (onBack != null) AppSpacing.gapX2l,

          // Icon badge
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primaryMuted,
              borderRadius: AppRadius.cardRadius,
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          AppSpacing.gapLg,

          // Title
          Text(title, style: AppTextStyles.headingLarge),
          AppSpacing.gapSm,

          // Subtitle
          Text(subtitle,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          AppSpacing.gapX3l,

          // Content
          content,
          AppSpacing.gapX3l,

          // Primary button
          button,
          AppSpacing.gapX2l,
        ],
      ),
    );
  }
}

// ── Step 1: Welcome ───────────────────────────────────────────────────────────

class _WelcomeStep extends ConsumerStatefulWidget {
  const _WelcomeStep();

  @override
  ConsumerState<_WelcomeStep> createState() => _WelcomeStepState();
}

class _WelcomeStepState extends ConsumerState<_WelcomeStep> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);

    return _StepScaffold(
      icon: HugeIcons.strokeRoundedWallet01,
      title: 'Welcome to\nTransactly',
      subtitle: 'Your SMS-powered finance tracker.\nWhat should we call you?',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            onChanged: notifier.setName,
            textCapitalization: TextCapitalization.words,
            style: AppTextStyles.bodyLarge,
            decoration: const InputDecoration(
              labelText: 'Your name',
              hintText: 'e.g. Grace',
              prefixIcon: Icon(HugeIcons.strokeRoundedUser),
            ),
            autofocus: true,
          ),
        ],
      ),
      button: ElevatedButton(
        onPressed: state.canProceedFromWelcome ? notifier.nextStep : null,
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.surfaceHigh,
          disabledForegroundColor: AppColors.textDisabled,
        ),
        child: const Text('Continue'),
      ),
    );
  }
}

// ── Step 2: Account ───────────────────────────────────────────────────────────

class _AccountStep extends ConsumerStatefulWidget {
  const _AccountStep();

  @override
  ConsumerState<_AccountStep> createState() => _AccountStepState();
}

class _AccountStepState extends ConsumerState<_AccountStep> {
  late final TextEditingController _numberController;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _numberController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);

    return _StepScaffold(
      icon: HugeIcons.strokeRoundedBank,
      title: 'Your first\naccount',
      subtitle: 'Enter the account number from\nyour bank SMS messages.',
      onBack: notifier.previousStep,
      content: Column(
        children: [
          TextField(
            controller: _numberController,
            onChanged: notifier.setAccountNumber,
            keyboardType: TextInputType.number,
            style: AppTextStyles.bodyLarge,
            decoration: const InputDecoration(
              labelText: 'Account Number',
              hintText: 'e.g. 1007135544',
            prefixIcon: Icon(HugeIcons.strokeRoundedBank),
            ),
          ),
          AppSpacing.gapLg,
          TextField(
            controller: _nameController,
            onChanged: notifier.setAccountName,
            textCapitalization: TextCapitalization.words,
            style: AppTextStyles.bodyLarge,
            decoration: const InputDecoration(
              labelText: 'Account Nickname',
              hintText: 'e.g. NBM Savings',
              prefixIcon: Icon(HugeIcons.strokeRoundedEdit01),
            ),
          ),
        ],
      ),
      button: ElevatedButton(
        onPressed: state.canProceedFromAccount ? notifier.nextStep : null,
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.surfaceHigh,
          disabledForegroundColor: AppColors.textDisabled,
        ),
        child: const Text('Continue'),
      ),
    );
  }
}

// ── Step 3: Bank selection ────────────────────────────────────────────────────

class _BankStep extends ConsumerWidget {
  const _BankStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);

    return _StepScaffold(
      icon: HugeIcons.strokeRoundedSmartPhone01,
      title: 'Who sends\nyour SMS?',
      subtitle: 'Select your bank or mobile money\nprovider.',
      onBack: notifier.previousStep,
      content: Column(
        children: kSupportedProviders.map((provider) {
          final isSelected = state.bankName == provider.name;
          return _ProviderTile(
            provider: provider,
            isSelected: isSelected,
            onTap: () => notifier.setProvider(provider),
          );
        }).toList(),
      ),
      button: ElevatedButton(
        onPressed: state.isLoading
            ? null
            : state.canFinish
                ? () => notifier.saveAccountAndContinue()
                : null,
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.surfaceHigh,
          disabledForegroundColor: AppColors.textDisabled,
        ),
        child: state.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textInverse,
                ),
              )
            : const Text('Continue'),
      ),
    );
  }
}

// ── Provider tile ─────────────────────────────────────────────────────────────

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({
    required this.provider,
    required this.isSelected,
    required this.onTap,
  });

  final SupportedProvider provider;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryMuted : AppColors.surface,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryMuted
                    : AppColors.surfaceHigh,
                borderRadius: AppRadius.inputRadius,
              ),
              child: Icon(
                provider.accountType.name == 'mobileMoney'
                    ? HugeIcons.strokeRoundedSmartPhone01
                    : HugeIcons.strokeRoundedBank,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textSecondary,
                size: 20,
              ),
            ),
            AppSpacing.hGapLg,

            // Name + type
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(provider.name, style: AppTextStyles.labelLarge),
                  Text(
                    provider.accountType.name == 'mobileMoney'
                        ? 'Mobile Money'
                        : 'Bank Account',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),

            // Check
            if (isSelected)
              const Icon(
                HugeIcons.strokeRoundedCheckmarkCircle01,
                color: AppColors.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

// ── Step 4: SMS Import ────────────────────────────────────────────────────────

enum _SmsStage { idle, requesting, scanning, done, error }

class _SmsImportStep extends ConsumerStatefulWidget {
  const _SmsImportStep();

  @override
  ConsumerState<_SmsImportStep> createState() => _SmsImportStepState();
}

class _SmsImportStepState extends ConsumerState<_SmsImportStep> {
  _SmsStage _stage = _SmsStage.idle;
  int _imported = 0;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      icon: HugeIcons.strokeRoundedMessage01,
      title: 'Import your\ntransactions',
      subtitle: 'We\'ll scan the last 24 months of\nSMS messages from your bank.',
      onBack: _stage == _SmsStage.idle
          ? ref.read(onboardingNotifierProvider.notifier).previousStep
          : null,
      content: _buildContent(),
      button: _buildButton(context),
    );
  }

  Widget _buildContent() {
    return switch (_stage) {
      _SmsStage.idle => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(
              icon: HugeIcons.strokeRoundedCheckmarkCircle01,
              color: AppColors.primary,
              text: 'Last 24 months of NBM messages',
            ),
            AppSpacing.gapMd,
            _InfoRow(
              icon: HugeIcons.strokeRoundedCheckmarkCircle01,
              color: AppColors.primary,
              text: 'Safe — nothing leaves your device',
            ),
            AppSpacing.gapMd,
            _InfoRow(
              icon: HugeIcons.strokeRoundedCheckmarkCircle01,
              color: AppColors.primary,
              text: 'You can skip this and import later',
            ),
          ],
        ),
      _SmsStage.requesting || _SmsStage.scanning => Center(
          child: Column(
            children: [
              const CircularProgressIndicator(
                  color: AppColors.primary, strokeWidth: 2.5),
              AppSpacing.gapLg,
              Text(
                _stage == _SmsStage.requesting
                    ? 'Requesting permission…'
                    : 'Scanning inbox…',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      _SmsStage.done => Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryMuted,
                borderRadius: AppRadius.cardRadius,
              ),
              child: const Icon(HugeIcons.strokeRoundedCheckmarkCircle01,
                  color: AppColors.primary, size: 28),
            ),
            AppSpacing.gapLg,
            Text(
              _imported == 0
                  ? 'No new transactions found'
                  : '$_imported transaction${_imported == 1 ? '' : 's'} imported',
              style: AppTextStyles.headingSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      _SmsStage.error => Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.expenseMuted,
                borderRadius: AppRadius.cardRadius,
              ),
              child: const Icon(HugeIcons.strokeRoundedAlert01,
                  color: AppColors.expense, size: 28),
            ),
            AppSpacing.gapLg,
            Text(
              _error ?? 'Permission denied.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
    };
  }

  Widget _buildButton(BuildContext context) {
    if (_stage == _SmsStage.done || _stage == _SmsStage.error) {
      return ElevatedButton(
        onPressed: () async {
          await ref
              .read(onboardingNotifierProvider.notifier)
              .completeOnboarding();
        },
        child: const Text('Go to Dashboard'),
      );
    }

    if (_stage == _SmsStage.scanning || _stage == _SmsStage.requesting) {
      return ElevatedButton(
        onPressed: null,
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.surfaceHigh,
        ),
        child: const Text('Scanning…'),
      );
    }

    return Column(
      children: [
        ElevatedButton(
          onPressed: _startImport,
          child: const Text('Scan Inbox'),
        ),
        AppSpacing.gapMd,
        OutlinedButton(
          onPressed: () async {
            await ref
                .read(onboardingNotifierProvider.notifier)
                .completeOnboarding();
          },
          child: const Text('Skip for now'),
        ),
      ],
    );
  }

  Future<void> _startImport() async {
    setState(() => _stage = _SmsStage.requesting);

    final telephony = another_telephony.Telephony.instance;
    final granted = await telephony.requestPhoneAndSmsPermissions ?? false;

    if (!granted) {
      setState(() {
        _stage = _SmsStage.error;
        _error = 'Permission denied. You can import later from the dashboard.';
      });
      return;
    }

    setState(() => _stage = _SmsStage.scanning);

    try {
      final result = await ref
          .read(smsImportServiceProvider)
          .importInitial(months: 24);
      setState(() {
        _stage    = _SmsStage.done;
        _imported = result.imported;
      });
    } catch (e) {
      setState(() {
        _stage = _SmsStage.error;
        _error = 'Import failed. You can try again from the dashboard.';
      });
    }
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
        Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
      ],
    );
  }
}