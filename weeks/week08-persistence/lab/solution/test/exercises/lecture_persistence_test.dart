import 'package:campus_companion/exercises/lecture_persistence.dart';
import 'package:campus_companion/exercises/lecture_reading_tip.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../sqlite_test_support.dart';

void main() {
  setUpAll(configureSqliteForTests);

  final flutterDocs = Bookmark(
    id: 'b1',
    title: 'JSON and serialization',
    url: 'https://docs.flutter.dev/data-and-backend/serialization/json',
    savedAt: DateTime(2026, 10, 2, 14, 5),
  );
  final driftDocs = Bookmark(
    id: 'b2',
    title: 'drift: getting started',
    url: 'https://drift.simonbinder.eu/setup/',
    savedAt: DateTime(2026, 10, 3, 9, 30),
  );

  group('Bookmark JSON', () {
    test('a date becomes an ISO-8601 string', () {
      expect(flutterDocs.toJson()['savedAt'], '2026-10-02T14:05:00.000');
    });

    test('toJson then fromJson gives an equal bookmark', () {
      expect(Bookmark.fromJson(flutterDocs.toJson()), flutterDocs);
    });
  });

  group('BookmarksExport', () {
    test('encode then decode gives the same list', () {
      final text = BookmarksExport.encode([flutterDocs, driftDocs]);
      expect(BookmarksExport.decode(text), [flutterDocs, driftDocs]);
    });

    test('rejects text that is not a reading list', () {
      expect(() => BookmarksExport.decode('[]'), throwsFormatException);
      expect(
        () => BookmarksExport.decode('{"format": "notes", "version": 1}'),
        throwsFormatException,
      );
      expect(
        () => BookmarksExport.decode(
          '{"format": "reading-list", "version": 2, "bookmarks": []}',
        ),
        throwsFormatException,
      );
      expect(
        () => BookmarksExport.decode(
          '{"format": "reading-list", "version": 1, "bookmarks": {}}',
        ),
        throwsFormatException,
      );
      expect(() => BookmarksExport.decode('not json'), throwsFormatException);
    });
  });

  group('ReadingPrefsStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('defaults when nothing is stored', () async {
      final store = ReadingPrefsStore(await SharedPreferences.getInstance());
      expect(store.load(), const ReadingPrefs());
    });

    test('save then load gives the same values', () async {
      final store = ReadingPrefsStore(await SharedPreferences.getInstance());
      const prefs = ReadingPrefs(density: ListDensity.compact, hideRead: true);
      await store.save(prefs);
      expect(store.load(), prefs);
    });

    test('the enum is stored by its name', () async {
      final shared = await SharedPreferences.getInstance();
      await ReadingPrefsStore(shared)
          .save(const ReadingPrefs(density: ListDensity.compact));
      expect(shared.getString('reading.density'), 'compact');
    });

    test('an unknown name falls back to the default', () async {
      SharedPreferences.setMockInitialValues({'reading.density': 'tiny'});
      final store = ReadingPrefsStore(await SharedPreferences.getInstance());
      expect(store.load().density, ListDensity.comfortable);
    });
  });

  group('BookmarksStore (real SQLite in memory)', () {
    late BookmarksDatabase db;
    late BookmarksStore store;

    setUp(() {
      db = BookmarksDatabase(NativeDatabase.memory());
      store = BookmarksStore(db);
    });

    tearDown(() => db.close());

    test('all returns the newest first', () async {
      await store.add(flutterDocs);
      await store.add(driftDocs);
      expect(await store.all(), [driftDocs, flutterDocs]);
    });

    test('add fails for an id that exists', () async {
      await store.add(flutterDocs);
      expect(() => store.add(flutterDocs), throwsA(isA<Exception>()));
    });

    test('markRead changes one row; unread leaves it out', () async {
      await store.add(flutterDocs);
      await store.add(driftDocs);

      expect(await store.markRead('b1'), 1);

      expect(await store.unread(), [driftDocs]);
    });

    test('removeRead deletes only the read bookmarks', () async {
      await store.add(flutterDocs);
      await store.add(driftDocs);
      await store.markRead('b2');

      expect(await store.removeRead(), 1);

      expect(await store.all(), [flutterDocs]);
    });
  });

  group('BookmarksDatabase migration', () {
    test('a version-1 database keeps its rows and gets isRead', () async {
      // Build the database as version 1 of the app left it: no is_read
      // column, and SQLite's user_version set to 1.
      final db = BookmarksDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute(
              'CREATE TABLE bookmarks (id TEXT NOT NULL PRIMARY KEY, '
              'title TEXT NOT NULL, url TEXT NOT NULL, '
              'saved_at INTEGER NOT NULL)',
            );
            raw.execute(
              "INSERT INTO bookmarks VALUES ('b1', 'Old', 'https://x', 0)",
            );
            raw.userVersion = 1;
          },
        ),
      );
      addTearDown(db.close);

      final list = await BookmarksStore(db).all();

      expect(list.single.title, 'Old');
      expect(list.single.isRead, isFalse);
      final version = await db
          .customSelect('PRAGMA user_version', variables: <Variable>[])
          .getSingle();
      expect(version.data.values.single, 2);
    });
  });

  group('dates', () {
    test('formatSaved uses the locale skeletons', () {
      expect(
        formatSaved(DateTime(2026, 10, 2, 14, 5)),
        'Saved Oct 2, 2026, 14:05',
      );
    });

    test('the skeleton table in the notes', () {
      final d = DateTime(2026, 10, 2, 14, 5);
      expect(DateFormat.yMMMMd().format(d), 'October 2, 2026');
      expect(DateFormat.MMMEd().format(d), 'Fri, Oct 2');
      expect(DateFormat.Hm().format(d), '14:05');
      // A narrow no-break space (U+202F) before PM, not a space.
      expect(DateFormat.jm().format(d), '2:05\u202FPM');
      expect(DateFormat('dd/MM/yyyy').format(d), '02/10/2026');
    });

    test('newestFirst sorts by savedAt, most recent first', () {
      expect(newestFirst([flutterDocs, driftDocs]), [driftDocs, flutterDocs]);
    });
  });

  group('FutureBuilder', () {
    Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

    testWidgets('ReadingTipScreen loads once, whatever rebuilds', (
      tester,
    ) async {
      var loads = 0;
      await tester.pumpWidget(
        wrap(
          ReadingTipScreen(
            loadTip: () async {
              loads++;
              return 'Read the error message first.';
            },
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Read the error message first.'), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.textContaining('Useful'));
        await tester.pumpAndSettle();
      }

      expect(find.text('Useful (3)'), findsOneWidget);
      expect(loads, 1);
    });

    testWidgets('ReadingTipScreen shows an error text', (tester) async {
      await tester.pumpWidget(
        wrap(ReadingTipScreen(loadTip: () async => throw Exception('offline'))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Could not load the tip'), findsOneWidget);
    });

    testWidgets('ReloadingTipScreen loads again on every rebuild', (
      tester,
    ) async {
      var loads = 0;
      await tester.pumpWidget(
        wrap(
          ReloadingTipScreen(
            loadTip: () async {
              loads++;
              return 'Tip';
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.textContaining('Useful'));
        await tester.pumpAndSettle();
      }

      expect(loads, 4);
    });
  });
}
