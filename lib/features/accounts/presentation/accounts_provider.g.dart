// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accounts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$accountsRepositoryHash() =>
    r'a3ea5aef107714d2d9181842a537b8ac71e5113a';

/// See also [accountsRepository].
@ProviderFor(accountsRepository)
final accountsRepositoryProvider = Provider<IAccountsRepository>.internal(
  accountsRepository,
  name: r'accountsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$accountsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AccountsRepositoryRef = ProviderRef<IAccountsRepository>;
String _$accountsStreamHash() => r'a94a9c55999660c726aeb9dcdac993d98a60222f';

/// See also [accountsStream].
@ProviderFor(accountsStream)
final accountsStreamProvider =
    AutoDisposeStreamProvider<List<Account>>.internal(
      accountsStream,
      name: r'accountsStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$accountsStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AccountsStreamRef = AutoDisposeStreamProviderRef<List<Account>>;
String _$activeAccountStreamHash() =>
    r'bb4447b52d30ea5d2ce93e85a6eca88324e216d8';

/// See also [activeAccountStream].
@ProviderFor(activeAccountStream)
final activeAccountStreamProvider =
    AutoDisposeStreamProvider<Account?>.internal(
      activeAccountStream,
      name: r'activeAccountStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$activeAccountStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveAccountStreamRef = AutoDisposeStreamProviderRef<Account?>;
String _$accountsNotifierHash() => r'caa30aab95fa8f44818c5d9d1c13363a96bbe9b8';

/// See also [AccountsNotifier].
@ProviderFor(AccountsNotifier)
final accountsNotifierProvider =
    AutoDisposeNotifierProvider<
      AccountsNotifier,
      AsyncValue<List<Account>>
    >.internal(
      AccountsNotifier.new,
      name: r'accountsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$accountsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AccountsNotifier = AutoDisposeNotifier<AsyncValue<List<Account>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
