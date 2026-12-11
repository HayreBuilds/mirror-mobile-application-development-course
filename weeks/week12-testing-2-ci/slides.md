---
marp: true
theme: course
title: "Week 12 — Testing II and quality"
paginate: true
footer: "Mobile Applications Development · Week 12 · Betsegaw Lemma · AAU"
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Testing II and quality

Integration tests · test levels · goldens · CI · DevTools · performance

Week 12 · Mobile Applications Development
B.Sc. Computer Science · Addis Ababa University

---

## Lecture topics

1. Integration tests: the whole app on a device
2. Choosing a test level
3. Golden tests: comparing pixels
4. Continuous integration, and reading a failed run
5. DevTools
6. Performance in practice

All of them belong to **CLO5**: test at every level, run the tests in CI, and measure performance with DevTools.

---

<!-- _class: lead -->

# 1 · Integration tests

---

## What widget tests cannot tell you

Widget tests use **fake** plugins, an **in-memory** database, **no** network.

They cannot prove that

- the app starts at all
- SQLite works on the device
- the permission dialog appears
- the pieces are connected

⇒ run the **real app** on a **real device**.

---

## The same API, a different foundation

```dart
// lab/starter/integration_test/app_test.dart
testWidgets('choosing Dark in settings survives a restart', (tester) async {
  await launch(tester);
  // … open Settings, tap Dark …
  await launch(tester);
  expect(
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
    Brightness.dark,
  );
});
```

```bash
flutter test integration_test/app_test.dart -d <device-id>
```

---

## `launch()`: build the whole app

```dart
// lab/starter/integration_test/app_test.dart
await tester.pumpWidget(
  ProviderScope(
    key: UniqueKey(),
    overrides: [
      eventsRepositoryProvider.overrideWithValue(
        InMemoryEventsRepository(delay: Duration.zero),
      ),
      nowProvider.overrideWithValue(DateTime(2026, 1, 1)),
      routerProvider.overrideWith(
        (ref) => createRouter(initialLocation: Routes.notes),
      ),
    ],
    child: const CampusCompanionApp(),
  ),
);
```

- Replace only what you are **not** testing: here the events API and the clock
- The database and the settings storage are **real**

---

<!-- _class: pause -->

## Why does `launch()` give the `ProviderScope` a new key?

What happens to a "restart" without it?

---

## Three habits for integration tests

- **Wait for real data**: `pumpAndSettle` stops when no frame is scheduled; a database answer can come later ⇒ `pumpUntilFound`
- **Clean up**: tests share the device's storage
- **Keep them few**: slow, need hardware; only the journeys that must never break

The first run of the events test found a real bug: two buttons with the same **hero tag** in tabs built side by side. No widget test had built both tabs.

---

## Widget test or integration test?

| | Widget test | Integration test |
|---|---|---|
| runs on | Dart VM, no screen | device or emulator |
| plugins | fakes | real |
| database, files | in memory | real |
| speed | milliseconds | seconds |
| answers | "does this screen behave?" | "does the app work?" |

---

<!-- _class: lead -->

# 2 · Choosing a test level

---

## What must be real?

| The behaviour depends on… | Level |
|---|---|
| only Dart code: a rule, a calculation | **unit** |
| a screen and its inputs | **widget** |
| the device, real plugins, a real database or server | **integration** |
| how it looks: spacing, colour, cut-off text | **golden** |

Choose the **lowest** level at which the test still means something.

A fake Firestore has **no security rules**: a widget test that "proves" a post is saved has never met them.

---

<!-- _class: lead -->

# 3 · Golden tests

---

## Comparing pixels

```dart
// lab/starter/test/exercises/lecture_golden_test.dart
testWidgets('room card, text twice as large', (tester) async {
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2)),
      child: page(const RoomCard(room: room)),
    ),
  );
  await expectLater(
    find.byType(RoomCard),
    matchesGoldenFile('images/room_card_large_text.png'),
  );
});
```

```bash
flutter test --update-goldens test/exercises/lecture_golden_test.dart
```

---

## What goldens catch

- a padding that moved
- a colour that changed
- text that now wraps or is **cut off**
- the **large-font** case, where layouts usually break

Every intentional design change makes them fail ⇒ make new images **and look at them**.

---

## Goldens on a team with different computers

Images made on Windows or macOS can differ by a few pixels from images made on Linux, the CI runner.

1. **Make the images on Linux**: a CI job started by hand uploads them; CI checks them on every push
2. **Do not run goldens in CI**: check them on the computer that made them

```bash
flutter test -x golden     # skip
flutter test -t golden     # only
```

This repository: images made on Linux, CI on Linux.

---

<!-- _class: lead -->

# 4 · Continuous integration

---

## "It works on my machine" cannot be checked

CI runs the same commands on a **clean machine** for every push.

The author of a broken change finds out at once, before a classmate does.

For the final project, **a green pipeline is part of the mark**.

---

## A workflow for the backend

```yaml
# weeks/week12-testing-2-ci/examples/backend-ci.yml
- uses: subosito/flutter-action@v2
  with:
    flutter-version: 3.47.7
    channel: stable
    cache: true

- run: dart pub get

- name: Check formatting
  run: dart format --output=none --set-exit-if-changed .

- name: Analyse
  run: dart analyze --fatal-infos

- name: Test with coverage
  run: dart test --coverage-path=coverage/lcov.info
```

A failed step **stops the job**. Quick checks first.

---

## What your app needs in addition

- **Generated files are committed** ⇒ run the generator, then `git diff --exit-code`
- **Format only the files people write**, not `*.g.dart`
- **Coverage without generated files**, floor **60 %** of the lines in the project
- **A second job** builds a debug APK
- **Integration tests**: on a schedule or before a release, not on every push

You write this workflow in the lab, from a list of requirements.

---

<!-- _class: pause -->

## Why does CI run the generator again and check `git diff`?

The app compiles and the tests pass. What can still be wrong?

---

## Reading a failed run

1. Find the **first** failed step: later steps did not run
2. Read up from the bottom to the first `Error:` line
3. Lines with `W` or `warning`: did the step continue after them?
4. Which file, which commit?
5. Why did it pass on the author's laptop?

The lab gives you a saved log to read.

---

<!-- _class: lead -->

# 5 · DevTools

---

## `flutter run`, then press `d`

| View | Finds |
|---|---|
| **Inspector** | the widget tree; why a widget is that size |
| **Performance** | frames over 16 ms; what was built during them |
| **CPU profiler** | where the time goes |
| **Memory** | allocations that never fall |
| **Network** | every request, with timing |
| **Logging** | `debugPrint`, framework events |

> Frame times: **profile** build. Rebuild counts: debug is fine, the count is the same.

---

<!-- _class: lead -->

# 6 · Performance in practice

---

## A board with 200 rooms

```dart
// lab/starter/lib/exercises/lecture_testing.dart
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
```

---

<!-- _class: pause -->

## How many `RoomCard`s rebuild when you tap Refresh?

---

## The rules, in order of how often they matter

1. **Rebuild the smallest widget possible**: move state down
2. **`const` everything you can**
3. **`ListView.builder`** for anything that can grow
4. **`ref.watch(p.select((x) => x.field))`**: rebuild only on what you use
5. **No work in `build`**: no sorting, parsing or I/O
6. **Size images for the screen**
7. **Release controllers, subscriptions, timers**

> And above all: **measure first**. A guess about what is slow is usually wrong.

---

## Lab topics

1. A note survives a restart: an integration test, made to fail for the right reason
2. Your own design: a test level for each lost-and-found behaviour
3. Golden tests, and how your team keeps them consistent with CI
4. A CI workflow from requirements, in your project repository
5. Read a failing CI log
6. DevTools: predict, measure, change
7. Extra task: an emulator job, more tests, or a golden for a whole screen

Checkpoint A after Task 3, Checkpoint B after Task 6, then the exit task.

---

## Before the next lecture

- Read `guides/ai-assisted-development.md` (in this repository)
- Bring one example of AI-generated code you used this term, and what you changed in it

---

<!-- _class: lead -->
<!-- _paginate: false -->

# Questions?

Notes, lab and quiz: github.com/betsegawlemma/mobile-application-development-course
