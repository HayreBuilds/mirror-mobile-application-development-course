# Saved assistant answer to a short prompt

**Prompt:** Write a Flutter Riverpod notifier for free rooms with a
loading and error state, and a test.

---

**Answer:**

Sure! Here is a simple implementation with an `AsyncNotifier`.

`lib/ai_check/free_rooms.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Room {
  const Room(this.name);

  final String name;
}

class FreeRoomsNotifier extends AsyncNotifier<List<Room>> {
  @override
  Future<List<Room>> build() => _fetchRooms();

  Future<List<Room>> _fetchRooms() async {
    // Simulate a network call.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return const [Room('Library 2'), Room('Lab 3')];
  }
}

final freeRoomsProvider = AsyncNotifierProvider<FreeRoomsNotifier, List<Room>>(
  FreeRoomsNotifier.new,
);
```

`test/ai_check/free_rooms_test.dart`:

```dart
import 'package:campus_companion/ai_check/free_rooms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts loading, then has the rooms', () async {
    final container = ProviderContainer.test();

    expect(container.read(freeRoomsProvider).isLoading, isTrue);

    final rooms = await container.read(freeRoomsProvider.future);
    expect(rooms.length, 2);
  });
}
```

`AsyncNotifier` gives you the loading and error states automatically:
while `build` runs the state is `AsyncLoading`, and if `build` throws
the state becomes `AsyncError`. In your widget, use
`ref.watch(freeRoomsProvider).when(...)` to show each state. Replace
`_fetchRooms` with your real API call.
