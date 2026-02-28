// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transactions_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$transactionsRepositoryHash() =>
    r'8607af9feeae49580b1bbb230685fee2288ea899';

/// See also [transactionsRepository].
@ProviderFor(transactionsRepository)
final transactionsRepositoryProvider =
    Provider<ITransactionsRepository>.internal(
      transactionsRepository,
      name: r'transactionsRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$transactionsRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TransactionsRepositoryRef = ProviderRef<ITransactionsRepository>;
String _$transactionsStreamHash() =>
    r'92cd38455f20e0e20a8221989eb42ca7ae9ed924';

/// All transactions for the active account, newest first
///
/// Copied from [transactionsStream].
@ProviderFor(transactionsStream)
final transactionsStreamProvider =
    AutoDisposeStreamProvider<List<Transaction>>.internal(
      transactionsStream,
      name: r'transactionsStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$transactionsStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TransactionsStreamRef = AutoDisposeStreamProviderRef<List<Transaction>>;
String _$recentTransactionsHash() =>
    r'578e1b4daef7edc484e313dc5b9fba11c2ac2f33';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Recent transactions for dashboard — not a stream, one-shot future
///
/// Copied from [recentTransactions].
@ProviderFor(recentTransactions)
const recentTransactionsProvider = RecentTransactionsFamily();

/// Recent transactions for dashboard — not a stream, one-shot future
///
/// Copied from [recentTransactions].
class RecentTransactionsFamily extends Family<AsyncValue<List<Transaction>>> {
  /// Recent transactions for dashboard — not a stream, one-shot future
  ///
  /// Copied from [recentTransactions].
  const RecentTransactionsFamily();

  /// Recent transactions for dashboard — not a stream, one-shot future
  ///
  /// Copied from [recentTransactions].
  RecentTransactionsProvider call({int limit = 5}) {
    return RecentTransactionsProvider(limit: limit);
  }

  @override
  RecentTransactionsProvider getProviderOverride(
    covariant RecentTransactionsProvider provider,
  ) {
    return call(limit: provider.limit);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'recentTransactionsProvider';
}

/// Recent transactions for dashboard — not a stream, one-shot future
///
/// Copied from [recentTransactions].
class RecentTransactionsProvider
    extends AutoDisposeFutureProvider<List<Transaction>> {
  /// Recent transactions for dashboard — not a stream, one-shot future
  ///
  /// Copied from [recentTransactions].
  RecentTransactionsProvider({int limit = 5})
    : this._internal(
        (ref) => recentTransactions(ref as RecentTransactionsRef, limit: limit),
        from: recentTransactionsProvider,
        name: r'recentTransactionsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$recentTransactionsHash,
        dependencies: RecentTransactionsFamily._dependencies,
        allTransitiveDependencies:
            RecentTransactionsFamily._allTransitiveDependencies,
        limit: limit,
      );

  RecentTransactionsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.limit,
  }) : super.internal();

  final int limit;

  @override
  Override overrideWith(
    FutureOr<List<Transaction>> Function(RecentTransactionsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: RecentTransactionsProvider._internal(
        (ref) => create(ref as RecentTransactionsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        limit: limit,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Transaction>> createElement() {
    return _RecentTransactionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is RecentTransactionsProvider && other.limit == limit;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, limit.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin RecentTransactionsRef on AutoDisposeFutureProviderRef<List<Transaction>> {
  /// The parameter `limit` of this provider.
  int get limit;
}

class _RecentTransactionsProviderElement
    extends AutoDisposeFutureProviderElement<List<Transaction>>
    with RecentTransactionsRef {
  _RecentTransactionsProviderElement(super.provider);

  @override
  int get limit => (origin as RecentTransactionsProvider).limit;
}

String _$transactionsNotifierHash() =>
    r'cd49f73527d4a2f0b619cdb070150446548da7be';

/// See also [TransactionsNotifier].
@ProviderFor(TransactionsNotifier)
final transactionsNotifierProvider =
    AutoDisposeNotifierProvider<
      TransactionsNotifier,
      AsyncValue<List<Transaction>>
    >.internal(
      TransactionsNotifier.new,
      name: r'transactionsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$transactionsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TransactionsNotifier =
    AutoDisposeNotifier<AsyncValue<List<Transaction>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
