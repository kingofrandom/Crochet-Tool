// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$counterRepositoryHash() => r'5d9f2519f47ab023a02398f439aabc4c019db03e';

/// See also [counterRepository].
@ProviderFor(counterRepository)
final counterRepositoryProvider =
    AutoDisposeProvider<CounterRepository?>.internal(
  counterRepository,
  name: r'counterRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$counterRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CounterRepositoryRef = AutoDisposeProviderRef<CounterRepository?>;
String _$countersHash() => r'e72093be1f208f5fa4ec6c5480f3bbdc2151130e';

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

/// See also [counters].
@ProviderFor(counters)
const countersProvider = CountersFamily();

/// See also [counters].
class CountersFamily extends Family<AsyncValue<List<Counter>>> {
  /// See also [counters].
  const CountersFamily();

  /// See also [counters].
  CountersProvider call(
    String projectId,
  ) {
    return CountersProvider(
      projectId,
    );
  }

  @override
  CountersProvider getProviderOverride(
    covariant CountersProvider provider,
  ) {
    return call(
      provider.projectId,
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
  String? get name => r'countersProvider';
}

/// See also [counters].
class CountersProvider extends AutoDisposeStreamProvider<List<Counter>> {
  /// See also [counters].
  CountersProvider(
    String projectId,
  ) : this._internal(
          (ref) => counters(
            ref as CountersRef,
            projectId,
          ),
          from: countersProvider,
          name: r'countersProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$countersHash,
          dependencies: CountersFamily._dependencies,
          allTransitiveDependencies: CountersFamily._allTransitiveDependencies,
          projectId: projectId,
        );

  CountersProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.projectId,
  }) : super.internal();

  final String projectId;

  @override
  Override overrideWith(
    Stream<List<Counter>> Function(CountersRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CountersProvider._internal(
        (ref) => create(ref as CountersRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        projectId: projectId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<Counter>> createElement() {
    return _CountersProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CountersProvider && other.projectId == projectId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, projectId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin CountersRef on AutoDisposeStreamProviderRef<List<Counter>> {
  /// The parameter `projectId` of this provider.
  String get projectId;
}

class _CountersProviderElement
    extends AutoDisposeStreamProviderElement<List<Counter>> with CountersRef {
  _CountersProviderElement(super.provider);

  @override
  String get projectId => (origin as CountersProvider).projectId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
