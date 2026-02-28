import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_state.freezed.dart';

enum OnboardingStep { welcome, account, bank }

@freezed
abstract class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(OnboardingStep.welcome) OnboardingStep step,
    @Default('') String name,
    @Default('') String accountNumber,
    @Default('') String accountName,
    @Default('') String bankName,
    @Default('') String smsSenderId,
    @Default(false) bool isLoading,
    String? error,
  }) = _OnboardingState;

  const OnboardingState._();

  bool get canProceedFromWelcome => name.trim().length >= 2;

  bool get canProceedFromAccount =>
      accountNumber.trim().isNotEmpty && accountName.trim().isNotEmpty;

  bool get canFinish => bankName.isNotEmpty;

  double get progress => switch (step) {
        OnboardingStep.welcome => 0.33,
        OnboardingStep.account => 0.66,
        OnboardingStep.bank    => 1.0,
      };
}