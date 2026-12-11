# Week 12 — Testing II and quality: integration tests, goldens, CI

**Outline:** an added industry topic that completes week 6. Testing is
15 % of the project rubric and CI is required for the final submission.
**Slides:** https://betsegawlemma.github.io/mobile-application-development-course/week12/
**Lab:** [lab/README.md](lab/README.md) · **Quiz:** [quiz.md](quiz.md)

## Learning outcomes

By the end of this week you can:

1. **Write** integration tests that exercise the whole app on a device,
   and **decide** which test level (unit, widget, integration or golden)
   a behaviour needs.
2. **Write** golden tests and **judge** when a pixel comparison is worth
   its maintenance cost, including on a team with different operating
   systems.
3. **Configure** continuous integration that checks generated files,
   formatting and analysis, runs the tests, enforces a coverage floor and
   builds the app, and **find the cause** of a failed run from its log.
4. **Use** Flutter DevTools to measure rebuilds and frame times.
5. **Apply** the common performance rules and **explain** why each one
   helps.

All five outcomes belong to course outcome **CLO5**: "Test applications
at unit, widget, integration and golden levels, run those tests in
continuous integration, and measure performance with Flutter DevTools".
Outcomes 4 and 5 are its last part.

## Before the lecture

- Read *Integration testing*: https://docs.flutter.dev/testing/integration-tests
- Skim *Flutter DevTools*: https://docs.flutter.dev/tools/devtools
- Make sure your project repository has a workflow that at least runs
  `flutter test`.

---

## 1. Integration tests

### Why this matters
Widget tests use fake plugins, a fake or in-memory database and no
network. They prove that a screen behaves correctly given its inputs.
They cannot prove that the app starts, that SQLite works on the device,
that the permission dialog appears, or that the pieces are connected
correctly. Integration tests run the **real app on a real device or
emulator**.

The lecture example is in the lab project, in
`integration_test/app_test.dart`. It builds the whole app with one
helper, `launch()`, and uses it twice to "restart" the app:

```dart
// weeks/week12-testing-2-ci/lab/starter/integration_test/app_test.dart
Future<void> launch(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        eventsRepositoryProvider.overrideWithValue(
          InMemoryEventsRepository(delay: Duration.zero),
        ),
        // A fixed clock before every sample event, so all of them are
        // upcoming whatever the date on the device.
        nowProvider.overrideWithValue(DateTime(2026, 1, 1)),
        routerProvider.overrideWith(
          (ref) => createRouter(initialLocation: Routes.notes),
        ),
      ],
      child: const CampusCompanionApp(),
    ),
  );
  await tester.pumpAndSettle();
}

testWidgets('choosing Dark in settings survives a restart', (tester) async {
  await launch(tester);

  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Dark'));
  await tester.pumpAndSettle();
  expect(
    Theme.of(tester.element(find.text('Dark'))).brightness,
    Brightness.dark,
  );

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

- The API is the same `WidgetTester` as week 6. What changes is what is
  underneath: the real plugins and the real storage of the device.
- **A restart must be real.** `pumpWidget` with a widget of the same type
  at the same place keeps the old element, so a second `ProviderScope`
  without a new key keeps all the old providers, and nothing is read
  from storage again. `key: UniqueKey()` makes Flutter throw the old one
  away.
- **Replace only what you are not testing.** Here the events API and the
  clock are replaced, because these tests are about navigation and
  storage; the database and the settings storage are real.
- **Wait for real data.** `pumpAndSettle` stops when no frame is
  scheduled, but an answer from a database or a server can arrive later.
  The lab's `pumpUntilFound` helper pumps until a widget appears, or
  fails after a time limit.
- **Clean up.** Tests run in the same app process one after another, so
  they share the device's storage. A test that leaves data behind changes
  the next run.
- **Keep them few.** They are slow and need hardware: write them for the
  journeys that must never break.

The first run of the events test in this repository failed with "There
are multiple heroes that share the same tag": the notes and events tabs
each had a `FloatingActionButton` with the default hero tag, and both
tabs are built side by side. No widget test had found it, because no
widget test built both tabs and then opened a page. The fix was a
`heroTag` for each button.

| | Widget test | Integration test |
|---|---|---|
| Runs on | the Dart VM, without a screen | a device or emulator |
| Plugins | fakes | real |
| Database, files | in memory | real |
| Speed | milliseconds | seconds |
| Answers | "does this screen behave?" | "does the app work?" |

---

## 2. Choosing a test level

Every behaviour can be tested at more than one level. Choose the lowest
level at which the test still means something. Ask one question: **what
must be real for this test to show that the behaviour works?**

| If the behaviour depends on… | Choose | Because |
|---|---|---|
| only Dart code: a calculation, a rule, a conversion | **unit** | it runs in milliseconds and can check every case |
| a screen and its inputs: what is shown, what a tap does, a form's validation | **widget** | a fake repository gives the screen any state you want |
| the device, real plugins, a real database or server, or several features together | **integration** | a fake cannot show it, by definition |
| how it looks: spacing, colours, text that is cut off at a large font | **golden** | no `expect` on the widget tree notices that text is hidden |

The levels are not a ranking. A higher level is slower and fails for
more reasons, so a failure tells you less about where the fault is. A
lower level cannot see what it replaced with a fake. The danger in both
directions: an integration test that checks a form's validation is slow
and adds nothing; a widget test with a fake Firestore that "proves" a
post is saved has never met the security rules.

The lab asks you to make these decisions for the lost-and-found feature
and to defend one of them.

---

## 3. Golden tests

A golden test renders a widget and compares the **pixels** with a stored
image. The lecture example is the `RoomCard` of
`lib/exercises/lecture_testing.dart`:

```dart
// weeks/week12-testing-2-ci/lab/starter/test/exercises/lecture_golden_test.dart
/// Puts a widget on a plain page of a fixed width, so that the image
/// depends only on the widget and the theme.
Widget page(Widget child, {double width = 360}) {
  return MaterialApp(
    theme: AppTheme.light,
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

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
flutter test --update-goldens test/exercises/lecture_golden_test.dart   # make or update the images
```

In tests, text is drawn with a test font in which every letter is a
filled box. The image shows where text is and how much space it takes,
not what it says. Open `room_card_large_text.png`: at twice the text
size, the room name no longer fits and is cut off. That is the kind of
problem goldens are for: the test passes, the widget tree is correct,
and only the picture shows it.

They catch what assertions do not: a padding that moved, a colour that
changed, text that now wraps or is cut off. The large-font case matters
most for accessibility, because layouts that look fine at the default
size often break when a user makes the system font larger.

**The cost.** Every intentional design change makes them fail; someone
must make new images and *look at* them. A broken layout that is
committed without looking becomes the new expected result.

**Different operating systems.** Images made on one operating system can
differ by a few pixels from images made on another, so a golden test
that passes on a Windows laptop can fail on the Linux computer that runs
CI. A team chooses one of two ways:

1. **Make the images on Linux** (in CI, with a job started by hand that
   uploads the new images), and let CI check them on every push. On
   other systems, skip them locally.
2. **Do not run goldens in CI**, and check them on the one computer that
   made them.

This repository uses the first way: its images were made on Linux, and
its CI runs on Linux. Tags make both ways possible:

```yaml
# weeks/week12-testing-2-ci/lab/starter/dart_test.yaml
tags:
  golden:
    description: Screenshot comparisons; regenerate with --update-goldens.
```

```bash
flutter test -x golden      # skip them
flutter test -t golden      # only them
```

Use goldens for a design system's components and for layouts that must
survive large fonts, not for every screen.

---

## 4. Continuous integration

### Why this matters
"It works on my machine" is not a statement anyone can check. CI runs
the same commands on a clean machine for every push, so the author of a
broken change finds out at once, before a classmate does. For the final
project a green pipeline is part of the mark.

The lecture example is a workflow for the course's REST backend, a Dart
server. Your app needs some of the same steps and some others, and you
write its workflow in the lab.

```yaml
# weeks/week12-testing-2-ci/examples/backend-ci.yml
jobs:
  check:
    name: Format, analyse and test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      # The Flutter SDK contains Dart, so the app and the backend pin one
      # version in the same way.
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

      # `dart test` can write an lcov report itself.
      - name: Test with coverage
        run: dart test --coverage-path=coverage/lcov.info

      # In lcov.info, each file has an LF line (lines found) and an LH
      # line (lines hit). The backend has no generated files.
      - name: Check coverage
        run: |
          percent=$(awk -F: '/^LF:/ { found += $2 } /^LH:/ { hit += $2 }
            END { printf "%.1f", 100 * hit / found }' coverage/lcov.info)
          echo "Line coverage: $percent%"
          awk -v p="$percent" 'BEGIN { exit (p >= 80) ? 0 : 1 }' || {
            echo "::error::Coverage $percent% is below the required 80%"
            exit 1
          }
```

A workflow is a list of steps. Each `run` is a shell command; a command
that ends with a non-zero exit code fails the step, and a failed step
stops the job. `::error::` at the start of a line makes GitHub show the
line as an error. GitHub runs a workflow only from `.github/workflows/`
at the top of a repository.

Each step encodes a rule the team agreed on:

- **Pin the SDK version** so that CI uses the same Flutter as everyone's
  machine.
- **Cache** the SDK and the packages, so that a run does not download
  them each time.
- **Format and analyse before the tests.** These steps are quick, so a
  mistake fails early, and style comments never reach code review.
- **Coverage with a floor**, so that the number cannot slowly fall. The
  project floor is **line coverage of at least 60 % in the project**,
  without generated files. (In week 6 you used coverage to find an
  untested branch, not to reach a number.)

A Flutter app with code generation needs more than the backend:

- **Generated files are committed** (so classmates and CI need no
  `build_runner`). CI runs the generator again; if `git diff` then shows
  a change, someone changed an annotated file and forgot to run the
  generator.
- **Format only the files people write.** The generator does not format
  its output the way `dart format` does, so a format check over
  `*.g.dart` files fails, and formatting them makes the generated-file
  check fail.
- **Coverage without generated files.** `tool/coverage.sh` in the lab
  project removes `*.g.dart` and `*.freezed.dart` from the report with
  `lcov --remove`; nobody writes tests for them.
- **A second job builds a debug APK.** It finds Android-only problems (a
  manifest mistake, a plugin that does not compile) that tests cannot.
- **Integration tests do not run on every push.** They need an emulator
  and take long. Run them on a schedule (`on: schedule`) or before a
  release.

### Reading a failed run

1. Find the **first** step marked as failed. The steps after it did not
   run, so they tell you nothing.
2. In that step, read from the bottom up to the first line that starts
   with `Error:` and the lines just above it. Lines that start with `W`
   or `warning` are usually not the cause: check whether the step
   continued after them.
3. Find the file and line the error names, and the commit that changed
   it.
4. Ask why the check passed on the author's laptop: a step the author
   did not run, a different SDK version, a different operating system,
   or a file that was not committed.
5. Run the failing command on your own computer, fix the cause, and run
   it again before you push.

> **Optional / Advanced.** Branch protection, so that `main` only
> accepts pull requests with a green run; `dependabot` for package
> updates; uploading the coverage file to a service that comments on
> pull requests; `flutter build appbundle` on a tag for release
> (week 14).

---

## 5. DevTools

`flutter run`, then press `d`, or run `dart devtools`. The views worth
knowing:

| View | Finds |
|---|---|
| **Flutter inspector** | the widget tree, why a widget is that size, the layout explorer for flex problems |
| **Performance** | frames over 16 ms (60 frames per second) or 8 ms (120 frames per second), and what was built during them |
| **CPU profiler** | which functions the time is spent in |
| **Memory** | leaks: allocations that never fall |
| **Network** | every HTTP request the app makes, with timing |
| **Logging** | `debugPrint` output, framework events |

Two switches help when you look for rebuilds: the widget rebuild counts
in DevTools, and `debugRepaintRainbowEnabled` (areas that are painted
again change colour).

**Measure frame times in a profile build** (`flutter run --profile`),
never in debug: debug builds are slow on purpose. Count rebuilds in a
debug run: the number of rebuilds is the same in both builds; the time
is not.

---

## 6. Performance in practice

The lecture example's `RoomBoard` has a rebuild problem on purpose:

```dart
// weeks/week12-testing-2-ci/lab/starter/lib/exercises/lecture_testing.dart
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
```

Every tap on *Refresh* calls `setState` in the widget that also builds
the list, so every card that is built rebuilds, although no card
changed. In the lecture you predict how many, measure it with DevTools,
and move the time into its own small widget. The lab's *Rebuild scope*
screen shows the same problem next to its fix.

The rules, in order of how often they matter:

1. **Rebuild the smallest widget possible.** Move state down into the
   widget that uses it; split big `build` methods into small widgets.
2. **`const` everything you can.** Flutter does not build a `const`
   widget again when its parent rebuilds; the `prefer_const_constructors`
   lint finds them.
3. **`ListView.builder`, never `ListView(children: [...])`** for lists
   that can grow: it builds only what is visible.
4. **`ref.watch(p.select((x) => x.field))`**, so that a provider change
   that does not touch your field does not rebuild you.
5. **Do not do work in `build`.** No sorting, no parsing, no I/O.
6. **Images**: size them for the screen; a full-resolution photo in a
   48-pixel avatar wastes memory.
7. **Release what you hold**: controllers, subscriptions, timers.

And the rule that governs all of them: **measure first**. Most code does
not need to be made faster, and a guess about what is slow is usually
wrong.

---

## Common mistakes

1. **Integration tests that duplicate widget tests**: slow and
   redundant. Keep them to journeys through the whole app.
2. **A "restart" that restarts nothing**: a second `ProviderScope`
   without a new key keeps the old providers, so a persistence test
   passes even when nothing is stored.
3. **Integration tests that leave data behind**: the second run
   behaves differently.
4. **Committing golden images without looking at them**: a broken
   layout becomes the new expected result.
5. **Golden images made on Windows or macOS, checked on Linux in CI**:
   the tests fail although nothing is wrong. Make them on Linux, or skip
   them in CI.
6. **CI without a pinned SDK version**: green on one day, red after a
   Flutter release, with no change to the code.
7. **Formatting and analysis only in the editor**: the first pull
   request from a different machine fails.
8. **Coverage counting generated files**: a high but meaningless
   number.
9. **Reading the last error in a CI log instead of the first failed
   step**: the later steps did not run.
10. **Profiling a debug build**: debug is slow on purpose; conclusions
    drawn from it are wrong.
11. **Making code faster without measuring**: effort spent on code that
    was never the problem.

## Industry note

Every professional Flutter repository has the pipeline from this week,
often with more: pull requests blocked until CI is green, coverage
reported as a comment, a nightly integration run on a farm of real
devices. When an interviewer asks "how do you know your app works?", a
good answer names the levels (unit, widget, integration, golden) and
what each is for, then the pipeline that runs them. The final project is
marked against that.

## Further reading

- Integration testing: https://docs.flutter.dev/testing/integration-tests
- Golden file testing: https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html
- DevTools: https://docs.flutter.dev/tools/devtools ·
  performance view: https://docs.flutter.dev/tools/devtools/performance
- Performance best practices: https://docs.flutter.dev/perf/best-practices
- `flutter-action` for GitHub Actions: https://github.com/subosito/flutter-action
- Android emulator in CI: https://github.com/ReactiveCircus/android-emulator-runner

## Key terms

All key terms of the course, in one list: [`guides/glossary.md`](../../guides/glossary.md).

- **integration test** — a test that runs the whole app on a device or
  an emulator, with the real plugins and storage.
- **`IntegrationTestWidgetsFlutterBinding`** — the binding that lets a
  `testWidgets` test run inside the real app on a device.
- **restart (in a test)** — building the app again with a new
  `ProviderScope`, so that every provider is created again and reads
  from storage.
- **test level** — how much of the app a test runs: unit, widget,
  integration or golden.
- **golden test** — a test that compares the pixels of a widget with a
  stored image.
- **golden image** — the stored image that a golden test compares with.
- **test font** — the font of widget tests, in which every letter is a
  filled box.
- **tag** — a label on a test (here `golden`) that lets you run or skip a
  group of tests with `-t` or `-x`.
- **continuous integration (CI)** — a server that runs the team's checks
  on a clean machine for every push.
- **workflow** — a YAML file in `.github/workflows/` that tells GitHub
  Actions which jobs to run and when.
- **job** — a group of steps that runs on one machine (a *runner*).
- **step** — one command or action in a job; a failed step stops the
  job.
- **artifact** — a file that a workflow run keeps for you to download,
  such as a coverage report or new golden images.
- **`workflow_dispatch`** — a trigger that lets you start a workflow by
  hand.
- **line coverage** — the share of code lines that the tests ran.
- **coverage floor** — the lowest coverage the pipeline accepts; below
  it, the job fails.
- **DevTools** — Flutter's tools for inspecting and measuring a running
  app.
- **profile build** — a build that is optimised like a release build but
  can still be measured with DevTools.
- **rebuild** — Flutter calling a widget's `build` method again.
- **frame** — one picture on the screen; at 60 frames per second each
  must be ready within about 16 ms.
