# Saved assistant answer 2

**Prompt:** I am using Flutter 3.47.7 with flutter_riverpod 3.3 and
riverpod_annotation 4 (code generation). In one Dart file, write a `Room`
class (id, name, seats), a `RoomsRepository` interface with
`Future<List<Room>> fetchFreeRooms()`, a provider for the repository, and
a notifier that loads the free rooms, exposes loading and error states,
and can refresh. Then write a unit test for the notifier, with a fake
repository, that also checks the error state.

---

**Answer:**

Here is a version with Riverpod code generation and a test for each state.

`lib/ai_check/free_rooms.dart`:

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'free_rooms.g.dart';

class Room {
  const Room({required this.id, required this.name, required this.seats});

  final String id;
  final String name;
  final int seats;
}

abstract interface class RoomsRepository {
  Future<List<Room>> fetchFreeRooms();
}

/// Replace this in main() (or in a test) with a real implementation.
@riverpod
RoomsRepository roomsRepository(Ref ref) =>
    throw UnimplementedError('Override roomsRepositoryProvider');

@riverpod
class FreeRooms extends _$FreeRooms {
  @override
  Future<List<Room>> build() {
    return ref.watch(roomsRepositoryProvider).fetchFreeRooms();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(roomsRepositoryProvider).fetchFreeRooms(),
    );
  }
}
```

`test/ai_check/free_rooms_test.dart`:

```dart
import 'package:campus_companion/ai_check/free_rooms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRoomsRepository implements RoomsRepository {
  FakeRoomsRepository({this.fail = false});

  bool fail;

  @override
  Future<List<Room>> fetchFreeRooms() async {
    if (fail) throw Exception('network down');
    return const [Room(id: 'r1', name: 'Library 2', seats: 6)];
  }
}

void main() {
  ProviderContainer makeContainer(FakeRoomsRepository fake) {
    final container = ProviderContainer.test(
      overrides: [roomsRepositoryProvider.overrideWithValue(fake)],
      retry: (retryCount, error) => null, // no automatic retries in tests
    );
    // Keep the auto-dispose provider alive for the whole test.
    container.listen(freeRoomsProvider, (previous, next) {});
    return container;
  }

  test('loads the free rooms', () async {
    final container = makeContainer(FakeRoomsRepository());

    final rooms = await container.read(freeRoomsProvider.future);

    expect(rooms.single.name, 'Library 2');
  });

  test('a failing repository gives an error state', () async {
    final container = makeContainer(FakeRoomsRepository(fail: true));

    await expectLater(
      container.read(freeRoomsProvider.future),
      throwsA(isA<Exception>()),
    );
    expect(container.read(freeRoomsProvider).hasError, isTrue);
  });

  test('refresh loads again after an error', () async {
    final fake = FakeRoomsRepository(fail: true);
    final container = makeContainer(fake);
    await expectLater(
      container.read(freeRoomsProvider.future),
      throwsA(isA<Exception>()),
    );

    fake.fail = false;
    await container.read(freeRoomsProvider.notifier).refresh();

    expect(container.read(freeRoomsProvider).value?.single.id, 'r1');
  });
}
```

How it works:

- `roomsRepositoryProvider` throws until it is overridden, so the app
  (in `main`) and the tests decide which repository is used.
- `FreeRooms.build` returns the future from the repository. Riverpod
  turns it into `AsyncLoading`, then `AsyncData` or `AsyncError`.
- `refresh` sets `AsyncLoading` and then uses `AsyncValue.guard`, which
  turns an error into `AsyncError`.
- In the test, `ProviderContainer.test` disposes the container at the end
  of the test, `retry: (retryCount, error) => null` turns off automatic
  retries, and `container.listen` keeps the provider alive.

Run `dart run build_runner build -d` to generate `free_rooms.g.dart`.
