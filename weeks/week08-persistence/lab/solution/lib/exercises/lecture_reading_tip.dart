// Week 8 lecture example, part 2 — a FutureBuilder that creates its
// future once, the same screen with the error, and a small app that shows
// the reading list of part 1 (lecture_persistence.dart).
//
//   ReadingTipScreen (FutureBuilder)       <->  AboutScreen (Task 5)
//
// Run it on its own (Android or iOS; drift does not run on the web):
//   flutter run -t lib/exercises/lecture_reading_tip.dart
// The tests are in test/exercises/lecture_persistence_test.dart.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';

import 'lecture_persistence.dart';

// ---------------------------------------------------------------------
// 6. FutureBuilder: create the future once
// ---------------------------------------------------------------------

/// Shows a reading tip that takes time to load. [loadTip] could read a
/// file or ask a server; here the caller decides.
class ReadingTipScreen extends StatefulWidget {
  const ReadingTipScreen({super.key, required this.loadTip});

  final Future<String> Function() loadTip;

  @override
  State<ReadingTipScreen> createState() => _ReadingTipScreenState();
}

class _ReadingTipScreenState extends State<ReadingTipScreen> {
  late final Future<String> _tip;
  int _likes = 0;

  @override
  void initState() {
    super.initState();
    _tip = widget.loadTip(); // ONCE, not in build
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FutureBuilder<String>(
          future: _tip,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Could not load the tip');
            }
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }
            return Text(snapshot.data!);
          },
        ),
        // Each tap rebuilds this widget. The tip is not loaded again,
        // because the future was created in initState.
        TextButton(
          onPressed: () => setState(() => _likes++),
          child: Text('Useful ($_likes)'),
        ),
      ],
    );
  }
}

/// The same screen with the error from the notes: the future is created
/// in `build`, so every rebuild starts a new load.
class ReloadingTipScreen extends StatefulWidget {
  const ReloadingTipScreen({super.key, required this.loadTip});

  final Future<String> Function() loadTip;

  @override
  State<ReloadingTipScreen> createState() => _ReloadingTipScreenState();
}

class _ReloadingTipScreenState extends State<ReloadingTipScreen> {
  int _likes = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FutureBuilder<String>(
          future: widget.loadTip(), // a new future on every build
          builder: (context, snapshot) => snapshot.hasData
              ? Text(snapshot.data!)
              : const CircularProgressIndicator(),
        ),
        TextButton(
          onPressed: () => setState(() => _likes++),
          child: Text('Useful ($_likes)'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// A small app to run the example on a phone or an emulator
// ---------------------------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = BookmarksStore(BookmarksDatabase(NativeDatabase.memory()));
  await store.add(
    Bookmark(
      id: 'b1',
      title: 'JSON and serialization',
      url: 'https://docs.flutter.dev/data-and-backend/serialization/json',
      savedAt: DateTime(2026, 10, 2, 14, 5),
    ),
  );
  await store.add(
    Bookmark(
      id: 'b2',
      title: 'drift: getting started',
      url: 'https://drift.simonbinder.eu/setup/',
      savedAt: DateTime(2026, 10, 3, 9, 30),
    ),
  );
  runApp(PersistenceApp(bookmarks: newestFirst(await store.all())));
}

class PersistenceApp extends StatelessWidget {
  const PersistenceApp({super.key, required this.bookmarks});

  final List<Bookmark> bookmarks;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reading list',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: Scaffold(
        appBar: AppBar(title: const Text('Week 8 example')),
        body: Column(
          children: [
            for (final b in bookmarks)
              ListTile(
                title: Text(b.title),
                subtitle: Text(formatSaved(b.savedAt)),
              ),
            Expanded(
              child: ReadingTipScreen(
                loadTip: () => Future.delayed(
                  const Duration(seconds: 1),
                  () => 'Read the error message first.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
