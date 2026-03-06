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
    r'd4768472c5a03652de8c2fb2589e649188e9e0c4';

/// Joins active budgets with real spending and category info.
/// Stream-based so the UI updates immediately when a budget is added/deleted.
///
/// Copied from [activeBudgetStatuses].
@ProviderFor(activeBudgetStatuses)
final activeBudgetStatusesProvider =
    AutoDisposeStreamProvider<List<BudgetStatus>>.internal(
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
    AutoDisposeStreamProviderRef<List<BudgetStatus>>;
String _$budgetsNotifierHash() => r'a0b2aba3b2df9ea4241ebf0cf9398c7de4ef71e4';

/// See also [BudgetsNotifier].
@ProviderFor(BudgetsNotifier)
final budgetsNotifierProvider =
    AutoDisposeNotifierProvider<BudgetsNotifier, void>.internal(
      BudgetsNotifier.new,
      name: r'budgetsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$budgetsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BudgetsNotifier = AutoDisposeNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
