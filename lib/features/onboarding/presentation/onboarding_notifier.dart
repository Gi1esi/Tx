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
      OnboardingStep.welcome => OnboardingStep.account,
      OnboardingStep.account => OnboardingStep.bank,
      OnboardingStep.bank    => OnboardingStep.bank,
    };
    state = state.copyWith(step: next, error: null);
  }

  void previousStep() {
    final prev = switch (state.step) {
      OnboardingStep.welcome => OnboardingStep.welcome,
      OnboardingStep.account => OnboardingStep.welcome,
      OnboardingStep.bank    => OnboardingStep.account,
    };
    state = state.copyWith(step: prev, error: null);
  }

  // ── Finish ─────────────────────────────────────────────────────────────────

  /// Creates the first account, saves user name, marks onboarding done.
  /// Returns true on success.
  Future<bool> finish() async {
    if (!state.canFinish) return false;

    state = state.copyWith(isLoading: true, error: null);

    try {
      // Save user name to prefs
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kUserNameKey, state.name.trim());

      // Create and save the first account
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

      // Mark onboarding complete
      await prefs.setBool(_kOnboardingDoneKey, true);

      // Invalidate the check so the router re-evaluates
      ref.invalidate(isOnboardingCompleteProvider);
      ref.invalidate(userNameProvider);

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Something went wrong. Please try again.',
      );
      return false;
    }
  }

  AccountType _resolveAccountType(String bankName) {
    final provider = kSupportedProviders.firstWhere(
      (p) => p.name == bankName,
      orElse: () => kSupportedProviders.first,
    );
    return provider.accountType;
  }
}