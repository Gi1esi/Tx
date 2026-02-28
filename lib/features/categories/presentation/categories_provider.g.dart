// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categories_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$categoriesRepositoryHash() =>
    r'd3318dc700c61f82ffec930dde3b849013490631';

/// See also [categoriesRepository].
@ProviderFor(categoriesRepository)
final categoriesRepositoryProvider = Provider<ICategoriesRepository>.internal(
  categoriesRepository,
  name: r'categoriesRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$categoriesRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CategoriesRepositoryRef = ProviderRef<ICategoriesRepository>;
String _$categoriesStreamHash() => r'97111fa1669979229bd8dbed137cd7ea8ae7a086';

/// See also [categoriesStream].
@ProviderFor(categoriesStream)
final categoriesStreamProvider =
    AutoDisposeStreamProvider<List<Category>>.internal(
      categoriesStream,
      name: r'categoriesStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$categoriesStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CategoriesStreamRef = AutoDisposeStreamProviderRef<List<Category>>;
String _$expenseCategoriesStreamHash() =>
    r'43ad09fb3149828c4811a42f9505a55a37d486ee';

/// Only expense categories — used when filtering transaction lists
///
/// Copied from [expenseCategoriesStream].
@ProviderFor(expenseCategoriesStream)
final expenseCategoriesStreamProvider =
    AutoDisposeStreamProvider<List<Category>>.internal(
      expenseCategoriesStream,
      name: r'expenseCategoriesStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$expenseCategoriesStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ExpenseCategoriesStreamRef =
    AutoDisposeStreamProviderRef<List<Category>>;
String _$incomeCategoriesStreamHash() =>
    r'd3650f80c42c0889a80cbc8a42a14bef47b6587e';

/// Only income categories
///
/// Copied from [incomeCategoriesStream].
@ProviderFor(incomeCategoriesStream)
final incomeCategoriesStreamProvider =
    AutoDisposeStreamProvider<List<Category>>.internal(
      incomeCategoriesStream,
      name: r'incomeCategoriesStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$incomeCategoriesStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef IncomeCategoriesStreamRef =
    AutoDisposeStreamProviderRef<List<Category>>;
String _$categoriesNotifierHash() =>
    r'320ab29e402c20ec20216596fb9586519acfc0dc';

/// See also [CategoriesNotifier].
@ProviderFor(CategoriesNotifier)
final categoriesNotifierProvider =
    AutoDisposeNotifierProvider<
      CategoriesNotifier,
      AsyncValue<List<Category>>
    >.internal(
      CategoriesNotifier.new,
      name: r'categoriesNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$categoriesNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CategoriesNotifier = AutoDisposeNotifier<AsyncValue<List<Category>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
