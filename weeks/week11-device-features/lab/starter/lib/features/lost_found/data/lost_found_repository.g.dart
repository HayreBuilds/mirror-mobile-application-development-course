// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lost_found_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(lostFoundRepository)
final lostFoundRepositoryProvider = LostFoundRepositoryProvider._();

final class LostFoundRepositoryProvider
    extends
        $FunctionalProvider<
          LostFoundRepository,
          LostFoundRepository,
          LostFoundRepository
        >
    with $Provider<LostFoundRepository> {
  LostFoundRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lostFoundRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lostFoundRepositoryHash();

  @$internal
  @override
  $ProviderElement<LostFoundRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LostFoundRepository create(Ref ref) {
    return lostFoundRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LostFoundRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LostFoundRepository>(value),
    );
  }
}

String _$lostFoundRepositoryHash() =>
    r'7feb3f8fbd877c4d36aaad61c6024a3e1d3cc9a7';

/// The board as a live stream. Watching it in a widget gives an
/// AsyncValue that updates whenever anyone changes the collection.

@ProviderFor(lostFoundItems)
final lostFoundItemsProvider = LostFoundItemsProvider._();

/// The board as a live stream. Watching it in a widget gives an
/// AsyncValue that updates whenever anyone changes the collection.

final class LostFoundItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LostItem>>,
          List<LostItem>,
          Stream<List<LostItem>>
        >
    with $FutureModifier<List<LostItem>>, $StreamProvider<List<LostItem>> {
  /// The board as a live stream. Watching it in a widget gives an
  /// AsyncValue that updates whenever anyone changes the collection.
  LostFoundItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lostFoundItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lostFoundItemsHash();

  @$internal
  @override
  $StreamProviderElement<List<LostItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LostItem>> create(Ref ref) {
    return lostFoundItems(ref);
  }
}

String _$lostFoundItemsHash() => r'bc9c278241196647bfbaaa011b2dd17edeabddac';

/// Actions that need the signed-in user.

@ProviderFor(LostFoundActions)
final lostFoundActionsProvider = LostFoundActionsProvider._();

/// Actions that need the signed-in user.
final class LostFoundActionsProvider
    extends $NotifierProvider<LostFoundActions, void> {
  /// Actions that need the signed-in user.
  LostFoundActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lostFoundActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lostFoundActionsHash();

  @$internal
  @override
  LostFoundActions create() => LostFoundActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$lostFoundActionsHash() => r'626331f709fe61fc1e38ef45e9c1395a4f7259cc';

/// Actions that need the signed-in user.

abstract class _$LostFoundActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
