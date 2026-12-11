// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(notesDatabase)
final notesDatabaseProvider = NotesDatabaseProvider._();

final class NotesDatabaseProvider
    extends $FunctionalProvider<NotesDatabase, NotesDatabase, NotesDatabase>
    with $Provider<NotesDatabase> {
  NotesDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesDatabaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesDatabaseHash();

  @$internal
  @override
  $ProviderElement<NotesDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NotesDatabase create(Ref ref) {
    return notesDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotesDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotesDatabase>(value),
    );
  }
}

String _$notesDatabaseHash() => r'1e52cf4bef0c16398d970fcc76e23ee9143601d8';

@ProviderFor(notesRepository)
final notesRepositoryProvider = NotesRepositoryProvider._();

final class NotesRepositoryProvider
    extends
        $FunctionalProvider<NotesRepository, NotesRepository, NotesRepository>
    with $Provider<NotesRepository> {
  NotesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesRepositoryHash();

  @$internal
  @override
  $ProviderElement<NotesRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NotesRepository create(Ref ref) {
    return notesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotesRepository>(value),
    );
  }
}

String _$notesRepositoryHash() => r'9bb58c3e248c55ecd07288ae85f0264672d2aee2';
