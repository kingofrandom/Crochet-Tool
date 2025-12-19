// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$projectRepositoryHash() => r'cdf02d9437ebc1cdb9b84051b9710360b0c940cc';

/// See also [projectRepository].
@ProviderFor(projectRepository)
final projectRepositoryProvider =
    AutoDisposeProvider<ProjectRepository?>.internal(
  projectRepository,
  name: r'projectRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$projectRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ProjectRepositoryRef = AutoDisposeProviderRef<ProjectRepository?>;
String _$projectListHash() => r'8d80158357db1c7389181d6f0720effb131a95c9';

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

/// See also [projectList].
@ProviderFor(projectList)
const projectListProvider = ProjectListFamily();

/// See also [projectList].
class ProjectListFamily extends Family<AsyncValue<List<Project>>> {
  /// See also [projectList].
  const ProjectListFamily();

  /// See also [projectList].
  ProjectListProvider call(
    String userId,
  ) {
    return ProjectListProvider(
      userId,
    );
  }

  @override
  ProjectListProvider getProviderOverride(
    covariant ProjectListProvider provider,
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
  String? get name => r'projectListProvider';
}

/// See also [projectList].
class ProjectListProvider extends AutoDisposeStreamProvider<List<Project>> {
  /// See also [projectList].
  ProjectListProvider(
    String userId,
  ) : this._internal(
          (ref) => projectList(
            ref as ProjectListRef,
            userId,
          ),
          from: projectListProvider,
          name: r'projectListProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$projectListHash,
          dependencies: ProjectListFamily._dependencies,
          allTransitiveDependencies:
              ProjectListFamily._allTransitiveDependencies,
          userId: userId,
        );

  ProjectListProvider._internal(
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
    Stream<List<Project>> Function(ProjectListRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ProjectListProvider._internal(
        (ref) => create(ref as ProjectListRef),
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
  AutoDisposeStreamProviderElement<List<Project>> createElement() {
    return _ProjectListProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectListProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProjectListRef on AutoDisposeStreamProviderRef<List<Project>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _ProjectListProviderElement
    extends AutoDisposeStreamProviderElement<List<Project>>
    with ProjectListRef {
  _ProjectListProviderElement(super.provider);

  @override
  String get userId => (origin as ProjectListProvider).userId;
}

String _$projectHash() => r'cf4f495d4c49c2360f167ba2a2feb1234846d3dc';

/// See also [project].
@ProviderFor(project)
const projectProvider = ProjectFamily();

/// See also [project].
class ProjectFamily extends Family<AsyncValue<Project?>> {
  /// See also [project].
  const ProjectFamily();

  /// See also [project].
  ProjectProvider call(
    String projectId,
  ) {
    return ProjectProvider(
      projectId,
    );
  }

  @override
  ProjectProvider getProviderOverride(
    covariant ProjectProvider provider,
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
  String? get name => r'projectProvider';
}

/// See also [project].
class ProjectProvider extends AutoDisposeStreamProvider<Project?> {
  /// See also [project].
  ProjectProvider(
    String projectId,
  ) : this._internal(
          (ref) => project(
            ref as ProjectRef,
            projectId,
          ),
          from: projectProvider,
          name: r'projectProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$projectHash,
          dependencies: ProjectFamily._dependencies,
          allTransitiveDependencies: ProjectFamily._allTransitiveDependencies,
          projectId: projectId,
        );

  ProjectProvider._internal(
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
    Stream<Project?> Function(ProjectRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ProjectProvider._internal(
        (ref) => create(ref as ProjectRef),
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
  AutoDisposeStreamProviderElement<Project?> createElement() {
    return _ProjectProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectProvider && other.projectId == projectId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, projectId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProjectRef on AutoDisposeStreamProviderRef<Project?> {
  /// The parameter `projectId` of this provider.
  String get projectId;
}

class _ProjectProviderElement extends AutoDisposeStreamProviderElement<Project?>
    with ProjectRef {
  _ProjectProviderElement(super.provider);

  @override
  String get projectId => (origin as ProjectProvider).projectId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
