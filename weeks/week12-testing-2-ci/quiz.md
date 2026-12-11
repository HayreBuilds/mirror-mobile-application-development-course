# Week 12 quiz — self-check

Answer on paper, without running code and before you open the answers or
any tool. Then open each answer to check. Week 12 is examined in the
final exam. Item 16 is marked as an exam-style question: it has the form
of a part of the final exam (`syllabus/exams.md`).

**1.** Name two things an integration test can check that a widget test
cannot.

<details><summary>Answer</summary>
Any two of: the app starts, real plugins work on the device, data
survives a restart because the real database is used, permission dialogs
appear, the whole app is connected correctly, the real backend (or its
emulator, with its security rules) accepts the data.
</details>

**2.** Why should an integration test clean up the data it creates?

<details><summary>Answer</summary>
Tests share the device's real storage, so leftovers change the starting
state of the next run and can make later tests pass or fail for the
wrong reason.
</details>

**3.** What does `matchesGoldenFile` compare, and how do you create the
file?

<details><summary>Answer</summary>
The rendered pixels of a widget against a stored image;
`flutter test --update-goldens` writes or updates it.
</details>

**4.** Why are golden tests tagged, and what goes wrong if the images are
made on Windows and checked on Linux?

<details><summary>Answer</summary>
The tag (`golden`) lets you run only them (`flutter test -t golden`) or
skip them (`flutter test -x golden`). Images made on one operating system
can differ by a few pixels from images made on another, so the golden
tests fail on the Linux CI runner although nothing is wrong. A team
either makes the images on Linux (for example with a CI job started by
hand that uploads them) and checks them in CI, or skips them in CI with
`-x golden` and checks them on the computer that made them. In this
repository the images are made on Linux and CI runs on Linux, so CI
checks them.
</details>

**5.** Which golden case is most likely to reveal a real accessibility
problem?

<details><summary>Answer</summary>
The large font scale (`TextScaler.linear(1.6)` or more): layouts that
look fine at the default size often overflow or cut text off when the
user makes the system font larger.
</details>

**6.** Why does the CI workflow run `build_runner` and then
`git diff --exit-code`?

<details><summary>Answer</summary>
Generated files are committed. If someone changed an annotated source
file without running the generator, the committed output no longer
matches, and the diff check finds it, although the app still compiles
and the tests still pass.
</details>

**7.** Why remove `*.g.dart` and `*.freezed.dart` from the coverage
report?

<details><summary>Answer</summary>
They are generated, nobody writes tests for them, and including them
makes the percentage meaningless, usually higher than it should be.
</details>

**8.** Why pin the Flutter version in the workflow?

<details><summary>Answer</summary>
So CI runs the same SDK as the developers; otherwise a new Flutter
release can break the build with no change to the code.
</details>

**9.** A screen rebuilds a thousand-row list every time a counter
changes. Give two fixes.

<details><summary>Answer</summary>
Move the counter into its own small widget so only it rebuilds; make the
list a `const` child; build the list with `ListView.builder` so that only
the visible rows are built; and/or use `ref.watch(provider.select(...))`
so the list only rebuilds on changes it uses.
</details>

**10.** Why must frame times be measured in a profile build rather than
a debug build?

<details><summary>Answer</summary>
Debug builds include assertions and unoptimised code and are much slower;
measurements taken there do not reflect what users experience. (The
number of rebuilds is the same in both builds; the time is not.)
</details>

**11.** For each behaviour, choose the test level (unit, widget,
integration or golden) and give one reason.

(a) A note saved in the editor appears in the list after the app is
restarted.
(b) The title of an event card is cut off at a large system font.
(c) `Note.copyWith(title: 'x')` keeps the note's id.
(d) Saving a note with an empty title shows an error and saves nothing.

<details><summary>Answer</summary>
(a) **Integration**: it depends on the real database file on the device
and on a real restart. (b) **Golden**: it is about pixels; no `expect`
on the widget tree notices hidden text. (c) **Unit**: pure Dart, no
widget, no storage. (d) **Widget**: the form's behaviour with a fake or
in-memory repository; check the error text and that the repository is
still empty. (This is the same reasoning as the week 6 test pyramid.)
</details>

**12.** A widget test passes with a mocked repository, but the app
crashes on a phone. Name two causes that a widget test cannot reveal,
and the test level that would.

<details><summary>Answer</summary>
Any two of: a plugin that is missing or fails on the device
(`MissingPluginException`, a permission that is not declared); the real
database (a missing migration, a file path); the real repository class,
which the mock replaced, throws or parses differently; two parts of the
app that work alone but conflict when both are built (for example two
buttons with the same hero tag in tabs that are built side by side); a
start-up step in `main()` (such as `Firebase.initializeApp`) that the
widget test never runs. An **integration test** on a device or emulator
would reveal them.
</details>

**13.** Trace a coverage check. After `flutter test --coverage`, the
report has three files:

| File | Lines found (LF) | Lines hit (LH) |
|---|---|---|
| `lib/notes_repository.dart` | 40 | 30 |
| `lib/notes_screen.dart` | 60 | 24 |
| `lib/notes_repository.g.dart` | 100 | 95 |

(a) What is the line coverage of the whole report? (b) What is it after
the generated file is removed? (c) The job fails below 60 %. Does it
pass?

<details><summary>Answer</summary>
(a) (30 + 24 + 95) / (40 + 60 + 100) = 149 / 200 = **74.5 %**.
(b) (30 + 24) / (40 + 60) = 54 / 100 = **54 %**. (c) **No**: 54 is below
60, so the step fails. The generated file hid that `notes_screen.dart` is
only 40 % covered; that is where the missing tests are.
</details>

**14.** Evaluate this integration test. A classmate wrote it, it passes,
and they say it proves that the display name is stored on the phone.

```dart
testWidgets('the display name survives a restart', (tester) async {
  await tester.pumpWidget(const ProviderScope(child: CampusCompanionApp()));
  await tester.pumpAndSettle();
  // … open Edit profile, type 'Hanna' into the name field, tap Save …
  await tester.pumpWidget(const ProviderScope(child: CampusCompanionApp()));
  await tester.pumpAndSettle();
  expect(find.text('Hanna'), findsOneWidget);
});
```

Give two reasons why it can pass even when the name is never stored,
and how to fix each.

<details><summary>Answer</summary>
(1) The "restart" is not real: the second `pumpWidget` puts a
`ProviderScope` of the same type at the same place, so Flutter keeps the
old one with all its providers, and the name comes from memory. Fix:
give each `ProviderScope` a new key (`key: UniqueKey()`). (2) `find.text`
also finds the text inside a text field: if Save failed and the edit
screen is still open, `'Hanna'` is found in the field. Fix: look for the
name inside the profile screen only (`find.descendant`), or check that
the edit screen is gone. A good check for the test itself: plant a fault
(do not write the name) and see the test fail.
</details>

**15.** Put these steps of a CI job in a good order and give one reason
for the order. One line is not needed: leave it out and say why.

```text
A  - run: flutter analyze --fatal-infos
B  - uses: actions/checkout@v4
C  - run: flutter test --coverage
D  - run: flutter pub get
E  - name: Check generated files are up to date
F  - run: flutter test --update-goldens
G  - uses: subosito/flutter-action@v2
H  - name: Check coverage
```

<details><summary>Answer</summary>
**B, G, D, E, A, C, H.** The code must be checked out before anything
else; the SDK must be installed before `pub get`; the packages before the
generator, the analyser and the tests. The quick checks (generated files,
analysis) come before the slow tests, so a simple mistake fails early.
The coverage check needs the report that `flutter test --coverage`
writes. **F** is not needed: `--update-goldens` writes new images instead
of checking them, so on every push it would make the golden tests pass
whatever the pixels are. (It belongs only in a job started by hand that
uploads the images for someone to look at.)
</details>

**16.** *(Exam-style question.)* A team's CI runs on Linux. Ayele works
on Windows. He adds four golden tests for a new `BookCard` widget, runs
`flutter test --update-goldens` on his laptop, checks that all tests
pass, and pushes. In CI, the four golden tests fail; each failure says
`Pixel test failed` with a small percentage of different pixels. Every
other test passes, and nothing in `lib/` changed in the commit.

(a) What is the most likely cause? (b) Describe two ways the team can
fix it permanently. (c) A teammate suggests: "Ayele should run
`--update-goldens` again and push." Will that help? Why, or why not?

<details><summary>Answer</summary>
(a) The images were made on Windows and are compared on Linux; images
from different operating systems can differ by a few pixels. Nothing in
the widget is wrong. (b) Either make the images on Linux: a CI job
started by hand (`workflow_dispatch`) runs `flutter test --update-goldens
--tags golden` and uploads the images as an artifact; someone looks at
them and commits them; on Windows the team runs `flutter test -x golden`.
Or skip goldens in CI (`flutter test -x golden`) and check them on the
computer that made them before each merge. (c) No: the images would
again be made on Windows, and CI would fail in the same way. Marking:
1 point for (a), 2 for two correct ways in (b), 1 for (c) with the
reason.
</details>

## Questions from earlier weeks

**17.** (From week 6) Why does a widget test of a screen usually replace
the repository with a fake, and what can such a test never show?

<details><summary>Answer</summary>
The fake makes the test fast and repeatable and lets it put the screen in
any state (data, empty, error) without a network or a database. It can
never show that the real repository works: that it really stores the
data, that the server or the security rules accept it, or that the real
plugins work on the device. That is the job of integration tests (and of
tests of the repository itself).
</details>

**18.** (From week 8) The drift tests open the notes database with
`NativeDatabase.memory()`. What do they prove, and what do they not
prove?

<details><summary>Answer</summary>
They prove that the SQL is right: the tables, the queries, the upsert and
the delete, and the migration steps, on a real SQLite engine. They do not
prove that the app opens the database file in the right place on the
phone or that the notes are still there after the app is closed and
opened again. A database in memory is gone when it is closed. That needs a test on
the device.
</details>
