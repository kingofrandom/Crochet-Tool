// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'yarn_stash_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$yarnStashRepositoryHash() =>
    r'5258281db36ee81a905319176e2f41b5d716b004';

/// See also [yarnStashRepository].
@ProviderFor(yarnStashRepository)
final yarnStashRepositoryProvider =
    AutoDisposeProvider<YarnStashRepository?>.internal(
  yarnStashRepository,
  name: r'yarnStashRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$yarnStashRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef YarnStashRepositoryRef = AutoDisposeProviderRef<YarnStashRepository?>;
String _$yarnStashListHash() => r'6f4b33fa3081e7e19deaa33fe26e34e7b2d0c587';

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

/// See also [yarnStashList].
@ProviderFor(yarnStashList)
const yarnStashListProvider = YarnStashListFamily();

/// See also [yarnStashList].
class YarnStashListFamily extends Family<AsyncValue<List<YarnStash>>> {
  /// See also [yarnStashList].
  const YarnStashListFamily();

  /// See also [yarnStashList].
  YarnStashListProvider call(
    String userId,
  ) {
    return YarnStashListProvider(
      userId,
    );
  }

  @override
  YarnStashListProvider getProviderOverride(
    covariant YarnStashListProvider provider,
  ) {
    return call(
      provider.userId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'yarnStashListProvider';
}

/// See also [yarnStashList].
class YarnStashListProvider extends AutoDisposeStreamProvider<List<YarnStash>> {
  /// See also [yarnStashList].
  YarnStashListProvider(
    String userId,
  ) : this._internal(
          (ref) => yarnStashList(
            ref as YarnStashListRef,
            userId,
          ),
          from: yarnStashListProvider,
          name: r'yarnStashListProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$yarnStashListHash,
          dependencies: YarnStashListFamily._dependencies,
          allTransitiveDependencies:
              YarnStashListFamily._allTransitiveDependencies,
          userId: userId,
        );

  YarnStashListProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  Override overrideWith(
    Stream<List<YarnStash>> Function(YarnStashListRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: YarnStashListProvider._internal(
        (ref) => create(ref as YarnStashListRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<YarnStash>> createElement() {
    return _YarnStashListProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is YarnStashListProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin YarnStashListRef on AutoDisposeStreamProviderRef<List<YarnStash>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _YarnStashListProviderElement
    extends AutoDisposeStreamProviderElement<List<YarnStash>>
    with YarnStashListRef {
  _YarnStashListProviderElement(super.provider);

  @override
  String get userId => (origin as YarnStashListProvider).userId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
