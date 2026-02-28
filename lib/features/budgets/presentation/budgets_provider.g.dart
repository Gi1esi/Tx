// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budgets_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$budgetsRepositoryHash() => r'3fada6d67ec80ebdd583278ec93001c0a22eb2fe';

/// See also [budgetsRepository].
@ProviderFor(budgetsRepository)
final budgetsRepositoryProvider = Provider<IBudgetsRepository>.internal(
  budgetsRepository,
  name: r'budgetsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$budgetsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BudgetsRepositoryRef = ProviderRef<IBudgetsRepository>;
String _$budgetsStreamHash() => r'a619cf3e68eb55531238910d2c8ca6ee72c4944e';

/// See also [budgetsStream].
@ProviderFor(budgetsStream)
final budgetsStreamProvider = AutoDisposeStreamProvider<List<Budget>>.internal(
  budgetsStream,
  name: r'budgetsStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$budgetsStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BudgetsStreamRef = AutoDisposeStreamProviderRef<List<Budget>>;
String _$activeBudgetStatusesHash() =>
    r'92bcde0b1585bdef0036caf86cebaebe443e85fa';

/// Joins active budgets with real spending and category info.
/// This is what the UI consumes — never raw Budget objects.
///
/// Copied from [activeBudgetStatuses].
@ProviderFor(activeBudgetStatuses)
final activeBudgetStatusesProvider =
    AutoDisposeFutureProvider<List<BudgetStatus>>.internal(
      activeBudgetStatuses,
      name: r'activeBudgetStatusesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$activeBudgetStatusesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveBudgetStatusesRef =
    AutoDisposeFutureProviderRef<List<BudgetStatus>>;
String _$budgetsNotifierHash() => r'396d8c555ca6edb79071deda4f74e568123da324';

/// See also [BudgetsNotifier].
@ProviderFor(BudgetsNotifier)
final budgetsNotifierProvider =
    AutoDisposeNotifierProvider<
      BudgetsNotifier,
      AsyncValue<List<Budget>>
    >.internal(
      BudgetsNotifier.new,
      name: r'budgetsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$budgetsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BudgetsNotifier = AutoDisposeNotifier<AsyncValue<List<Budget>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
