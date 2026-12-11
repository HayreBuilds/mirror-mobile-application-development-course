// The week 12 lecture example: a study-room board.
//
// - `RoomCard` is the widget of the golden tests in
//   test/exercises/lecture_golden_test.dart (light theme and a large font).
// - `RoomBoard` has a rebuild problem on purpose: the "last checked" time
//   lives in the state of the widget that also builds the list, so every
//   tap on Refresh rebuilds every visible card. The lecture finds it with
//   DevTools and fixes it live.
//
// Run it on a phone or an emulator:
//   flutter run -t lib/exercises/lecture_testing.dart            (rebuild counts)
//   flutter run --profile -t lib/exercises/lecture_testing.dart  (frame times)
import 'package:flutter/material.dart';

/// A study room in the library.
class Room {
  const Room({required this.name, required this.seats, required this.isFree});

  final String name;
  final int seats;
  final bool isFree;
}

/// Two hundred rooms, enough to scroll.
final sampleRooms = [
  for (var i = 1; i <= 200; i++)
    Room(name: 'Room ${100 + i}', seats: 2 + i % 6, isFree: i % 3 != 0),
];

/// One room: its name, the number of seats, and whether it is free.
class RoomCard extends StatelessWidget {
  const RoomCard({required this.room, super.key});

  final Room room;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.meeting_room_outlined),
        title: Text(room.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${room.seats} seats'),
        trailing: Chip(
          label: Text(room.isFree ? 'Free' : 'Busy'),
          backgroundColor: room.isFree
              ? colors.primaryContainer
              : colors.errorContainer,
        ),
      ),
    );
  }
}

/// The board. The rebuild problem is described at the top of this file.
class RoomBoard extends StatefulWidget {
  const RoomBoard({this.now = DateTime.now, super.key});

  /// The clock, so that a test can fix the time.
  final DateTime Function() now;

  @override
  State<RoomBoard> createState() => _RoomBoardState();
}

class _RoomBoardState extends State<RoomBoard> {
  DateTime _lastChecked = DateTime(2026, 10, 14, 9);

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(_lastChecked).format(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Study rooms')),
      body: Column(
        children: [
          ListTile(
            title: Text('Last checked at $time'),
            trailing: FilledButton(
              onPressed: () => setState(() => _lastChecked = widget.now()),
              child: const Text('Refresh'),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: sampleRooms.length,
              itemBuilder: (context, index) =>
                  RoomCard(room: sampleRooms[index]),
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: RoomBoard()),
  );
}
