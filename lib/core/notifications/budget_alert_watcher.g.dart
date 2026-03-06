// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_alert_watcher.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$budgetAlertWatcherHash() =>
    r'ed62015b48727782d02fe8e03ed8981bfcc69852';

/// Watches active budget statuses and fires a local notification
/// the first time each threshold (90 / 95 / 100) is crossed.
/// Marks the threshold as fired in the DB so it never repeats.
///
/// Copied from [BudgetAlertWatcher].
@ProviderFor(BudgetAlertWatcher)
final budgetAlertWatcherProvider =
    NotifierProvider<BudgetAlertWatcher, void>.internal(
      BudgetAlertWatcher.new,
      name: r'budgetAlertWatcherProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$budgetAlertWatcherHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BudgetAlertWatcher = Notifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
