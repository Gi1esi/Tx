import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_provider.dart';
import '../domain/onboarding_state.dart';
import '../domain/supported_providers.dart';

part 'onboarding_notifier.g.dart';

const _kOnboardingDoneKey = 'onboarding_complete';
const _kUserNameKey = 'user_name';

// ── Onboarding complete check ──────────────────────────────────────────────

@Riverpod(keepAlive: true)
Future<bool> isOnboardingComplete(Ref ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_kOnboardingDoneKey) ?? false;
}

@Riverpod(keepAlive: true)
Future<String> userName(Ref ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_kUserNameKey) ?? '';
}

// ── Wizard notifier ────────────────────────────────────────────────────────

@riverpod
class OnboardingNotifier extends _$OnboardingNotifier {
  @override
  OnboardingState build() => const OnboardingState();

  // ── Field updates ──────────────────────────────────────────────────────────

  void setName(String value) => state = state.copyWith(name: value, error: null);

  void setAccountNumber(String value) =>
      state = state.copyWith(accountNumber: value, error: null);

  void setAccountName(String value) =>
      state = state.copyWith(accountName: value, error: null);

  void setProvider(SupportedProvider provider) => state = state.copyWith(
        bankName: provider.name,
        smsSenderId: provider.smsSenderId,
        error: null,
      );

  // ── Navigation ─────────────────────────────────────────────────────────────

  void nextStep() {
    final next = switch (state.step) {
      OnboardingStep.welcome   => OnboardingStep.account,
      OnboardingStep.account   => OnboardingStep.bank,
      OnboardingStep.bank      => OnboardingStep.smsImport,
      OnboardingStep.smsImport => OnboardingStep.smsImport,
    };
    state = state.copyWith(step: next, error: null);
  }

  void previousStep() {
    final prev = switch (state.step) {
      OnboardingStep.welcome   => OnboardingStep.welcome,
      OnboardingStep.account   => OnboardingStep.welcome,
      OnboardingStep.bank      => OnboardingStep.account,
      OnboardingStep.smsImport => OnboardingStep.bank,
    };
    state = state.copyWith(step: prev, error: null);
  }

  // ── Step 3: Save account and advance to SMS import ─────────────────────────

  /// Creates the first account and saves user name.
  /// Does NOT mark onboarding complete — that happens after SMS import.
  Future<bool> saveAccountAndContinue() async {
    if (!state.canFinish) return false;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kUserNameKey, state.name.trim());

      final account = Account(
        id: const Uuid().v4(),
        name: state.accountName.trim(),
        accountNumber: state.accountNumber.trim(),
        bankName: state.bankName,
        smsSenderId: state.smsSenderId,
        accountType: _resolveAccountType(state.bankName),
        currency: 'MWK',
        isActive: true,
        createdAt: DateTime.now(),
      );

      await ref.read(accountsRepositoryProvider).addAccount(account);

      state = state.copyWith(
        isLoading: false,
        step: OnboardingStep.smsImport,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Something went wrong. Please try again.',
      );
      return false;
    }
  }

  // ── Step 4: Complete onboarding after SMS import ───────────────────────────

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingDoneKey, true);
    ref.invalidate(isOnboardingCompleteProvider);
    ref.invalidate(userNameProvider);
  }

  AccountType _resolveAccountType(String bankName) {
    final provider = kSupportedProviders.firstWhere(
      (p) => p.name == bankName,
      orElse: () => kSupportedProviders.first,
    );
    return provider.accountType;
  }
}