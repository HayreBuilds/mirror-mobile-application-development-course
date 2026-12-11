# Lab 12 — Integration tests, goldens and CI

**Starter:** `lab/starter/` · **Solution:** `lab/solution/` appears in the repository after the lab week

## Goal

You complete the testing levels and put a pipeline around them. You write
an integration test and make it fail for the right reason, decide which
test level each lost-and-found behaviour needs, write golden tests and
decide how your team keeps them consistent with the CI machine. Then you
write a CI workflow from a list of requirements, run it in your group's
project repository, read a failing CI log, and measure rebuilds with
Flutter DevTools.

## How this lab works

- **AI-use level.** Under each task heading you find its level (see
  `syllabus/policies.md`): **0** No AI, **1** Explain only, **2** Review,
  **3** Draft and verify. Most tasks are level 2: you write the code or
  the workflow first, then you may ask an assistant to review it. Task 5
  is level 1: reading a failing log and finding the cause is the skill
  that the exit task and the final exam check without an assistant. The
  extra task is level 3.
- **Two checkpoints.** A TA signs **Checkpoint A** (after Task 3) and
  **Checkpoint B** (after Task 6). At each checkpoint the TA points at one
  line of your code or your workflow and asks what happens if you remove
  it or change it. Predict first, then try it.
- **Minimum for the checkpoint.** If you are short of time, finish the
  steps marked *Minimum* first.
- **Worked examples.** Each task is similar to one lecture example, but
  not the same. Read the example, close it, then write your own.
  - Integration tests: the first two tests in
    `integration_test/app_test.dart` (the events feed, and a theme that
    survives a restart), with the `launch()` helper.
  - Golden tests: `test/exercises/lecture_golden_test.dart`, for the
    `RoomCard` of `lib/exercises/lecture_testing.dart`.
  - CI: `weeks/week12-testing-2-ci/examples/backend-ci.yml`, a workflow
    for the course's REST backend (a Dart server, not a Flutter app).
- **Interface and tests, not code.** The `TODO(lab)` comments say *what*
  must be true, not *how*.
- **Exit task.** The lab ends with a short task on paper, with your laptop
  closed.
- **Stuck?** Read "If you are stuck" near the end of this file before you
  open anything else.

## Setup

Every `cd` below starts from the root of the course repository.

```bash
dart tool/start_lab.dart 12 ../mad-labs-UGR-XXXX-YY   # once: copies the starter into your lab repository
cd ../mad-labs-UGR-XXXX-YY/week12
flutter pub get                 # or: flutter pub get --offline
flutter analyze --fatal-infos   # clean
flutter test                    # passes: the lab's new tests are not written yet
```

The generated `*.g.dart` and `*.freezed.dart` files are already in the
starter. Run `dart run build_runner build -d` only if you change a file
that has a `part '*.g.dart'` or `part '*.freezed.dart'` line.

Tasks 1, 2 and 6 need a phone or a running Android emulator:

```bash
flutter devices
```

Task 2 also needs the Firebase emulators (the same as in labs 10 and 11),
in a second terminal:

```bash
cd weeks/week10-firebase/firebase
firebase emulators:start --only auth,firestore,storage
```

Task 4 needs a GitHub repository and a network connection to see the
runs. Without a network, run each step's command in a terminal, in the
order of your workflow, and push when you have a connection again.

Copy the prediction tables of this lab into one file, `predictions.md`.

## Tasks

### Task 1 — A note survives a restart

**AI-use level:** 2 — Review. Write the test yourself; then you may ask
an assistant to review it.

**1a — The integration test (Minimum).** In the `TODO(lab)` slot of
`integration_test/app_test.dart`, write the test *a note written in the
app is still there after a restart*. The requirement:

1. start at the notes list with `launch()`;
2. create a note through the UI, with a title that no earlier run can
   have left behind;
3. restart with `launch()` and wait until the note is in the list
   (`pumpUntilFound` in `integration_test/integration_helpers.dart`);
4. delete the note again, so that the next run starts from the same
   state.

Look at the two tests above the slot first: they show `launch()`, a
restart, and how to find a widget by its icon or tooltip.

```bash
flutter test integration_test/app_test.dart -d <device-id>
```

**1b — Make it fail for the right reason (Minimum).** A test that has
never failed may test nothing. Plant a fault that only a real restart can
find: in `lib/features/notes/data/db/notes_database.dart`, replace the
line `return NativeDatabase.createInBackground(file);` with
`return NativeDatabase.memory();`. The notes are now kept in memory, not
in the file. Fill in the prediction column first.

| Command | Prediction: pass or fail? Why? | What you saw | Same? |
|---|---|---|---|
| `flutter analyze --fatal-infos` | | | |
| `flutter test` (the unit and widget tests) | | | |
| your integration test on the device | | | |

Keep the failing output of your integration test on screen or take a
screenshot: you show it at Checkpoint A. If your test passes with the
fault, it does not restart the app: find out why before you go on. Then
undo the change and run the test again.

**1c (Minimum).** Run your test twice in a row. In `predictions.md`,
write in two sentences what would go wrong without step 4 of the
requirement, and why a unique title alone is not enough.

### Task 2 — Your own design: which level tests what?

**AI-use level:** 2 — Review. Make the decisions and write the test
yourself first; then you may ask an assistant to criticise them.

**(Minimum)** Look at the lost-and-found feature: the board, the post
form, the actions menu, and the `LostItem` class. The requirement:

1. In `TEST_LEVELS.md`, list **four** behaviours that a user of
   lost-and-found depends on. For each, choose **one** test level (unit,
   widget, integration or golden) and give one reason. Use each level at
   most twice, and mark exactly one behaviour "integration".
2. Write the integration test for that behaviour in the `TODO(lab)` slot
   of `integration_test/lost_found_test.dart`. The file already starts
   Firebase on the emulators, creates a new signed-in user for each test,
   and has a `launch()` helper and a first test that shows the board.
   The test must clean up what it creates.

Run it with the emulators running:

```bash
flutter test integration_test/lost_found_test.dart -d <device-id> \
  --dart-define=USE_FIREBASE_EMULATOR=true
```

On a physical phone, also pass
`--dart-define=FIREBASE_EMULATOR_HOST=<your computer's address>`.

At Checkpoint A the TA picks one behaviour that you did **not** mark
"integration" and asks why it does not need a device.

<details><summary>Step-by-step help</summary>

1. For each behaviour, ask: what must be real for this test to mean
   something? Only Dart code; a screen with fake data; the device, the
   plugins and the Firebase emulators; or the pixels?
2. Look at the tests that already exist in
   `test/features/lost_found/`. Which levels are they? What do they
   replace with a fake?
3. A fake Firestore has no security rules and no server. Which behaviour
   depends on the rules or on the data coming back from the server?
4. In the integration test, think about what the user does (the + button,
   the *What is it?* field, the Save button) and what you check: on the
   screen, and in Firestore. `FirebaseFirestore.instance` is the real
   SDK talking to the emulator.
5. `find.text` also finds the text inside a text field. To find a post on
   the board only, use
   `find.descendant(of: find.byType(LostFoundScreen), matching: ...)`.

</details>

### Task 3 — Golden tests

**AI-use level:** 2 — Review.

**3a (Minimum).** In `test/goldens/event_card_golden_test.dart`, write
four golden tests for `EventCard`, following the `TODO(lab)` comment:
light theme, dark theme, a very long title at 320 px, and text 1.6 times
larger (`TextScaler.linear(1.6)`). The worked example is
`test/exercises/lecture_golden_test.dart`.

```bash
flutter test --update-goldens test/goldens
```

Before you open the images, write which of the four you expect to look
different from the others, and why. Then **open the four images** in
`test/goldens/images/`. Commit only images you have looked at.

**3b (Minimum).** Fill in the prediction column, then change one colour
in `lib/core/theme/app_theme.dart` and run the golden tests only.

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| `flutter test -t golden`: which tests fail? | | | |
| `flutter test -x golden`: which tests fail? | | | |
| Which files does Flutter write into `test/goldens/failures/`, and what does each one show? | | | |

Undo the colour change.

**3c — Goldens and the CI machine (Minimum).** The CI runner of Task 4
is a Linux computer. Golden images made on Windows or macOS can differ
by a few pixels from images made on Linux, so a golden test that passes
on your laptop can fail in CI. Choose one of two options for your group's
project, and write the choice and one reason in `DECISIONS.md`:

1. **Make the images on Linux.** Add a job to the workflow that runs
   only when you start it by hand (`workflow_dispatch`), runs
   `flutter test --update-goldens --tags golden`, and uploads
   `test/goldens/images/` as an artifact. You download the images, look
   at them and commit them. CI then runs the golden tests with the
   others. On a laptop that is not Linux, run `flutter test -x golden`.
2. **Do not run goldens in CI.** CI runs `flutter test -x golden`, and
   one person in the team runs the golden tests on the computer that
   made the images, before each merge.

If you work on Linux, you still choose: your teammates may not.

**Checkpoint A (TA, Minimum: Tasks 1–3):**

1. Run your notes integration test on the device. Show the failing
   output from Task 1b, and explain why `flutter test` did not find the
   fault.
2. Explain what `launch()` does to the providers, and what would happen
   to your test without the `UniqueKey`.
3. Show `TEST_LEVELS.md` and your lost-and-found integration test
   running. **Defend one decision**: the TA picks a behaviour you did
   not mark "integration".
4. Show the four images and say which problem each one would catch.
   Show your Task 3b table.
5. Explain your choice in `DECISIONS.md`. The TA may ask: *a teammate
   on Windows runs `flutter test` and three golden tests fail; what do
   you tell them?*

### Task 4 — A CI workflow from requirements

**AI-use level:** 2 — Review. Write the workflow yourself from the
requirements; then you may ask an assistant to review it.

**4a (Minimum).** In `.github/workflows/ci.yml`, write the steps of the
`test` job. The `TODO(lab)` comment lists the requirements and their
order. The worked example `weeks/week12-testing-2-ci/examples/backend-ci.yml`
has some of the same steps for a different project, and some that your
app does not need. Two things it does not show:

- the generated-file check: run the generator, then let `git diff
  --exit-code` fail the step when a file changed;
- the files that people write: `git ls-files '*.dart'` lists the Dart
  files in the repository, and `grep -v` removes lines that match.

`tool/coverage.sh` already shows how `lcov` removes generated files from
a coverage report.

Add what your Task 3c decision needs: the manual goldens job (option 1)
or `-x golden` on the test step (option 2).

**4b — Break each check (Minimum).** GitHub runs a workflow only from
`.github/workflows/` at the top of a repository. Put your starter project
in a new repository of your own (private is fine), so that its
`.github/` folder is at the top, push, and wait for a green run. Then
break one check per commit, and fill in the prediction column before
each push.

| Commit | Prediction: which step fails, and what will the message say? | Step that failed, and the message (quote it) | Same? |
|---|---|---|---|
| Change the body of a `@riverpod` function without running `build_runner` | | | |
| Add two spaces at the start of a line in a file you wrote | | | |
| Add an unused import | | | |

Fix each one before the next commit.

Your lab repository keeps this project in `week12/`, so GitHub does not
run the workflow there. When 4b and 4c are done, copy the final
`.github/workflows/ci.yml` back into `week12/` and commit it there as
task 4. Put the link to the scratch repository's runs in `CI_LOG.md`.

**4c — A coverage floor (Minimum).** The project floor is **line
coverage of at least 60 % in the project**, without generated files. (In
week 6 you used coverage to find an untested branch, not to reach a
number.) Make the job fail below 60 %. To see that the step can fail,
set the floor to 99 for one push, then set it back.

**4d — In your project (Minimum).** Copy the workflow into your group's
project repository and make it green there. If your project's line
coverage is under 60 %, write the missing tests: the final rubric's
Testing row asks for at least 60 % line coverage.

### Task 5 — Read a failing CI log

**AI-use level:** 1 — Explain only. You may ask what a word in the log
means; you find the cause yourself.

**(Minimum)** Open `weeks/week12-testing-2-ci/lab/ci_logs/failing-run.log`.
It is the log of a failed run of the reference workflow. Answer in
`CI_LOG.md`:

1. Which step failed? Which steps did not run at all?
2. Which file differs, and which line in it?
3. What did the student change in the commit, and in which file? (Open
   that file in the starter and find the class.)
4. Why do `flutter analyze` and `flutter test` pass on the student's
   laptop?
5. Which commands fix it, and which file must be committed?
6. Two lines in the log start with `W`. Do they cause the failure? How
   do you know?

### Task 6 — DevTools: predict, measure, change

**AI-use level:** 2 — Review.

Measuring performance is part of course outcome CLO5. Count rebuilds in
a debug run (`flutter run`). Measure frame times in a profile run
(`flutter run --profile`), because a debug build is slow on purpose. The
number of rebuilds is the same in both; the time is not.

**6a (Minimum).** Open *Rebuild scope* from the drawer. Read
`lib/features/playground/presentation/performance_screen.dart` and fill
in the prediction column. Then measure: in DevTools, turn on the widget
rebuild counts and tap **Tick** once in each version. If you cannot find
the counts, add `debugPrint('row $index built');` as the first line of
`_Row.build`, count the lines, and remove it afterwards.

| Question | Prediction | What you measured | Same? |
|---|---|---|---|
| Wasteful version: how many `_Row` widgets build on one tap of **Tick**? | | | |
| Careful version: how many? | | | |
| Why is the wasteful number not 1000? | | | |
| Profile run, performance view: the slowest frame after a tap, in each version (ms) | | | |

**6b (Minimum).** Find one widget elsewhere in the app that rebuilds more
than it needs to, and change it (a `const`, a smaller widget, or `select`
on a provider). Record the widget, the change, and the rebuild count
before and after in `PERFORMANCE.md`. If the widget you measure turns
out to be fine, record the numbers that show it, and try another one.

**Checkpoint B (TA, Minimum: Tasks 4–6):**

1. Show your workflow and explain the order of the steps. The TA points
   at one step and asks what happens if it is removed.
2. Show your Task 4b table with the three quoted messages.
3. Show the run that failed because of the coverage floor, and the run
   that passed.
4. Show a green run in your **project** repository.
5. Explain your answers in `CI_LOG.md`.
6. Show your Task 6a table and `PERFORMANCE.md`. Explain one row where
   your prediction was wrong.
7. The TA reads your AI note.

### Task 7 — Extra task

**AI-use level:** 3 — Draft and verify.

Choose one:

- Add the commented-out emulator job to the workflow (see
  `android-emulator-runner`) and run `integration_test/app_test.dart` in
  CI on a schedule (`on: schedule`). Record how long a run takes.
- Write the tests for the three behaviours of `TEST_LEVELS.md` that you
  did not mark "integration", at the levels you chose.
- Write a golden test for a whole screen (the events feed with three
  events) and explain what makes it more fragile than a golden test of
  one card.

## If you are stuck

Try each level in order, and stop as soon as you can continue.

**Task 1a — the notes integration test**
1. *Question:* which of the two given tests already does a restart, and
   what does it check after the restart?
2. *Steps:* (1) `launch()`; (2) tap the `FloatingActionButton`; (3) a
   title from the time; (4) `enterText` into the *Title* field, then tap
   the *Save* tooltip; (5) `launch()` again; (6) wait for the title in
   the list; (7) drag the note to the left and check it is gone.
3. *Completion:* fill in the two blanks.
   ```dart
   final inList = find.descendant(
     of: find.byType(NotesScreen),
     matching: find.text(title),
   );
   await tester.tap(find.byTooltip('Save'));
   await pumpUntilFound(tester, inList);
   ________________
   ________________
   await tester.drag(inList, const Offset(-500, 0));
   ```

**Task 1b — the test passes with the fault**
1. *Question:* when you call `pumpWidget` with a new `ProviderScope` of
   the same type at the same place, does Flutter build a new one or keep
   the old one?
2. *Look at:* the comment above `launch()`.
3. *Check:* did you call `launch()` a second time *before* you looked for
   the note?

**Task 2 — the test levels**
1. *Question:* for each behaviour, what is the smallest thing that must
   be real for the test to mean something?
2. *Steps:* open "Step-by-step help" under Task 2.
3. *Look at:* the test *a signed-in user sees the board* in
   `integration_test/lost_found_test.dart`, and *posting adds an item to
   the live list* in `test/features/lost_found/lost_found_flow_test.dart`:
   the same steps for a user, at two levels.

**Task 3a — the golden tests**
1. *Question:* what must stay the same between two runs so that the
   pixels are the same? (Think of the width, the theme and the text
   size.)
2. *Steps:* (1) an `Event` for all four tests; (2) a helper that puts a
   widget in a `MaterialApp` with a theme, on a page of a given width;
   (3) one `testWidgets` per image with `expectLater` and
   `matchesGoldenFile`; (4) for the large text, wrap the page in a
   `MediaQuery`.
3. *Look at:* `test/exercises/lecture_golden_test.dart`: the same shape
   for another widget, with two images.

**Task 4a — the workflow**
1. *Question:* which of your steps is quickest, and which needs the
   results of an earlier one?
2. *Steps:* (1) a step with a `name` and a multi-line `run: |`;
   (2) after a command that fails, `|| { echo "::error::..."; exit 1; }`
   prints a message and stops; (3) check the YAML indentation: every
   step starts with `- ` at the same column.
3. *Completion:* fill in the blank.
   ```yaml
   - name: Check formatting
     run: |
       dart format --output=none --set-exit-if-changed \
         ________________
   ```

**Task 4c — the coverage floor**
1. *Question:* `lcov --summary` prints a line such as
   `lines......: 71.3% (812 of 1139 lines)`. How do you get the number
   out of it?
2. *Steps:* (1) install `lcov`; (2) remove the generated files from
   `coverage/lcov.info` into a new file; (3) take the percentage from the
   summary of the new file; (4) compare it with 60 and fail with a
   message.
3. *Look at:* the "Check coverage" step of `backend-ci.yml`: it compares a
   percentage in the same way, with another floor and another way of
   computing the number.

## Exit task

At the end of the lab, close your laptop. The TA gives you one short
question on paper. It is like the tasks in this lab but not the same. You
have until the TA collects the papers. It is worth 2 of the 10 points and
shows you, and the instructor, what you can do without help.

## Rubric (10 points)

The TA records a level for each row and writes one "Next step" line for
you. Rows worth one point are marked 0 or 1.

| What is checked | Not yet | Working | Can explain and change it |
|---|---|---|---|
| **Checkpoint A** — notes integration test with clean-up; `TEST_LEVELS.md` with one decision defended; lost-and-found integration test; four golden images inspected; Task 3b table; golden decision explained | 0 | 1 | 2 |
| **Test seen failing for the right reason (show the TA)** — the Task 1b output with the planted fault, and why `flutter test` missed it | 0 | 1 | 2 |
| **Checkpoint B: CI checks** — the `test` job with the required steps in the required order; three deliberate failures, each with the message quoted and the fix | 0 | 1 | 1 |
| **Checkpoint B: coverage floor** — generated files removed; the job fails below 60 % (failing and passing run shown) | 0 | 1 | 1 |
| **Checkpoint B: project repository** — the workflow green in your group's project repository | 0 | 1 | 1 |
| **Checkpoint B: log and DevTools** — `CI_LOG.md` answers; Task 6a table and `PERFORMANCE.md` with before and after numbers; AI note | 0 | 1 | 1 |
| **Exit task** (marked 0–2 by the TA from the key) | | | |

*Next step (written by the TA):* ______________________________

## AI note

Add a file `AI_NOTE.md` with three lines. The TA reads it at
Checkpoint B.

1. Which task did you use an assistant for (or "none")?
2. What did it get wrong, or what did you not understand?
3. What did you check yourself, and how?

## Submit

Lab work is individual. Push your lab work (with your tests, your golden
images and your `.github/workflows/ci.yml`), `predictions.md`,
`TEST_LEVELS.md`, `DECISIONS.md`, `CI_LOG.md`, `PERFORMANCE.md` and
`AI_NOTE.md` to `week12/` of your lab repository by the start of the
next lab. Add a link to a green CI run in your project repository at the
top of `CI_LOG.md`.

Make at least one commit for each required task, with the week and the
task in the message, for example `feat(week12): task 2 <what changed>`,
and push. Before the deadline, run `dart tool/check_lab_commits.dart
../mad-labs-UGR-XXXX-YY 12` from the root of the course repository. Your
work is collected from GitHub at the start of the next lab. A required
task without a commit costs 1 of the 10 rubric points (see
`guides/lab-repository.md`).
