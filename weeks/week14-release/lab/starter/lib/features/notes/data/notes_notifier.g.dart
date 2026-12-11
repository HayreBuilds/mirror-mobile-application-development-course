// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The list of notes, loaded from and written to a [NotesRepository].
///
/// An AsyncNotifier: `build` is asynchronous (it reads storage), so the
/// state is an `AsyncValue<List<Note>>`. Every mutation writes to the
/// repository and then assigns a new list to `state`.

@ProviderFor(Notes)
final notesProvider = NotesProvider._();

/// The list of notes, loaded from and written to a [NotesRepository].
///
/// An AsyncNotifier: `build` is asynchronous (it reads storage), so the
/// state is an `AsyncValue<List<Note>>`. Every mutation writes to the
/// repository and then assigns a new list to `state`.
final class NotesProvider extends $AsyncNotifierProvider<Notes, List<Note>> {
  /// The list of notes, loaded from and written to a [NotesRepository].
  ///
  /// An AsyncNotifier: `build` is asynchronous (it reads storage), so the
  /// state is an `AsyncValue<List<Note>>`. Every mutation writes to the
  /// repository and then assigns a new list to `state`.
  NotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesHash();

  @$internal
  @override
  Notes create() => Notes();
}

String _$notesHash() => r'6b4f80944bf1b80029958413b10c24dad278fe8e';

/// The list of notes, loaded from and written to a [NotesRepository].
///
/// An AsyncNotifier: `build` is asynchronous (it reads storage), so the
/// state is an `AsyncValue<List<Note>>`. Every mutation writes to the
/// repository and then assigns a new list to `state`.

abstract class _$Notes extends $AsyncNotifier<List<Note>> {
  FutureOr<List<Note>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Note>>, List<Note>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Note>>, List<Note>>,
              AsyncValue<List<Note>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Derived state: pinned first, then most recently updated. Empty while
/// the notes are still loading.

@ProviderFor(sortedNotes)
final sortedNotesProvider = SortedNotesProvider._();

/// Derived state: pinned first, then most recently updated. Empty while
/// the notes are still loading.

final class SortedNotesProvider
    extends $FunctionalProvider<List<Note>, List<Note>, List<Note>>
    with $Provider<List<Note>> {
  /// Derived state: pinned first, then most recently updated. Empty while
  /// the notes are still loading.
  SortedNotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sortedNotesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sortedNotesHash();

  @$internal
  @override
  $ProviderElement<List<Note>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Note> create(Ref ref) {
    return sortedNotes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Note> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Note>>(value),
    );
  }
}

String _$sortedNotesHash() => r'ceb1a7a5bd9a2fc1f0fdfff5d5ef2c4c714662ea';

/// One note by id, or null.

@ProviderFor(noteById)
final noteByIdProvider = NoteByIdFamily._();

/// One note by id, or null.

final class NoteByIdProvider extends $FunctionalProvider<Note?, Note?, Note?>
    with $Provider<Note?> {
  /// One note by id, or null.
  NoteByIdProvider._({
    required NoteByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'noteByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$noteByIdHash();

  @override
  String toString() {
    return r'noteByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Note?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Note? create(Ref ref) {
    final argument = this.argument as String;
    return noteById(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Note? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Note?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NoteByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$noteByIdHash() => r'0fa8fe5955ecf7de2e587a34d2dae04e22b0be6f';

/// One note by id, or null.

final class NoteByIdFamily extends $Family
    with $FunctionalFamilyOverride<Note?, String> {
  NoteByIdFamily._()
    : super(
        retry: null,
        name: r'noteByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One note by id, or null.

  NoteByIdProvider call(String id) =>
      NoteByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'noteByIdProvider';
}
