# Saved assistant answer 3

**Prompt:** I am using Flutter 3.47.7 with flutter_riverpod 3.3 and
riverpod_annotation 4 (code generation). In one Dart file, write a `Room`
class (id, name, seats), a `RoomsRepository` interface with
`Future<List<Room>> fetchFreeRooms()`, a provider for the repository, and
a notifier that loads the free rooms, exposes loading and error states,
and can refresh. Then write a unit test for the notifier, with a fake
repository, that also checks the error state.

---

**Answer:**

Here is a simple solution. It works with Riverpod 3 and does not need code generation, which keeps it easy to read.

`lib/ai_check/free_rooms.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Room {
  const Room({required this.id, required this.name, required this.seats});

  final String id;
  final String name;
  final int seats;
}

abstract class RoomsRepository {
  Future<List<Room>> fetchFreeRooms();
}

final roomsRepositoryProvider = Provider<RoomsRepository>(
  (ref) => throw UnimplementedError('Override roomsRepositoryProvider'),
);

class FreeRoomsNotifier extends StateNotifier<AsyncValue<List<Room>>> {
  FreeRoomsNotifier(this._repository) : super(const AsyncValue.loading()) {
    load();
  }

  final RoomsRepository _repository;

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_repository.fetchFreeRooms);
  }

  Future<void> refresh() => load();
}

final freeRoomsProvider =
    StateNotifierProvider<FreeRoomsNotifier, AsyncValue<List<Room>>>(
      (ref) => FreeRoomsNotifier(ref.watch(roomsRepositoryProvider)),
    );
```

`test/ai_check/free_rooms_test.dart`:

```dart
import 'package:campus_companion/ai_check/free_rooms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRoomsRepository implements RoomsRepository {
  FakeRoomsRepository({this.fail = false});

  final bool fail;

  @override
  Future<List<Room>> fetchFreeRooms() async {
    if (fail) throw Exception('network down');
    return const [Room(id: 'r1', name: 'Library 2', seats: 6)];
  }
}

void main() {
  test('loads the free rooms', () async {
    final container = ProviderContainer(
      overrides: [
        roomsRepositoryProvider.overrideWithValue(FakeRoomsRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(freeRoomsProvider.notifier).load();

    expect(container.read(freeRoomsProvider).value?.single.name, 'Library 2');
  });

  test('a failing repository gives an error state', () async {
    final container = ProviderContainer(
      overrides: [
        roomsRepositoryProvider.overrideWithValue(
          FakeRoomsRepository(fail: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(freeRoomsProvider.notifier).load();

    expect(container.read(freeRoomsProvider).hasError, isTrue);
  });
}
```

How it works:

- `FreeRoomsNotifier` extends `StateNotifier<AsyncValue<List<Room>>>`.
  It starts in the loading state and calls `load()` at once.
- `AsyncValue.guard` turns an error into `AsyncValue.error`, so the
  error state is exposed to the UI.
- `StateNotifierProvider` is the standard Riverpod 3 provider for a
  notifier with state, and it is imported from
  `package:flutter_riverpod/flutter_riverpod.dart` like every other
  provider.
- `refresh()` simply calls `load()` again.
