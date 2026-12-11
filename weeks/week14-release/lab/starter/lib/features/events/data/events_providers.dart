import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/event.dart';
import 'events_repository.dart';

part 'events_providers.g.dart';

/// All events, loaded from the repository. An AsyncNotifier since week 9
/// so the feed can be changed (create, edit, delete) as well as read.
@riverpod
class Events extends _$Events {
  EventsRepository get _repo => ref.read(eventsRepositoryProvider);

  @override
  Future<List<Event>> build() => _repo.fetchAll();

  /// Re-fetches from the server (pull to refresh). Keeps the old list on
  /// screen while loading instead of showing a spinner.
  Future<void> refresh() async {
    state = await AsyncValue.guard(_repo.fetchAll);
  }

  /// Sends the event to the server and adds the returned copy (with its
  /// server id) to the list. Throws AppException on failure.
  Future<Event> create(Event draft) async {
    final created = await _repo.create(draft);
    state = AsyncData([...?state.value, created]);
    return created;
  }

  /// Sends the changed event to the server (the repository's `update`)
  /// and puts the returned copy in place of the old one. Throws
  /// AppException on failure. The name is not `update` because
  /// AsyncNotifier already has a method with that name.
  Future<Event> edit(Event changed) async {
    final saved = await _repo.update(changed);
    state = AsyncData([
      for (final e in state.value ?? const <Event>[])
        e.id == saved.id ? saved : e,
    ]);
    // The detail screen watches the event by id; load it again.
    ref.invalidate(eventProvider(saved.id));
    return saved;
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    state = AsyncData([...?state.value?.where((e) => e.id != id)]);
  }
}

/// One event by id. A family; loads on its own so a deep link works even
/// before the feed has loaded.
@riverpod
Future<Event?> event(Ref ref, String id) {
  return ref.watch(eventsRepositoryProvider).fetchById(id);
}

/// The clock, as a provider, so screens that split upcoming/past can be
/// tested with a fixed time.
@riverpod
DateTime now(Ref ref) => DateTime.now();
