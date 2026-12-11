# Lab 14 — Release, localisation and accessibility

**Starter:** `lab/starter/` · **Solution:** `lab/solution/` appears in the repository after the lab week

## Goal

Make Campus Companion ready to hand to someone else: translated by
you, readable by a screen reader, and built as a signed release. Then do
the same checks on your group's project, which is due on Wednesday 30 December 2026: an accessibility audit with TalkBack, a release checklist, and a
privacy policy with a data-safety table. The project work counts twice:
once in this lab, and once in the final submission.

## How this lab works

- **AI-use level.** Under each task heading you find its level (see
  `syllabus/policies.md`): **0** No AI, **1** Explain only, **2** Review,
  **3** Draft and verify. In Task 1 your own translation is level 0: you
  are the expert in the language, and the task checks that. Comparing it
  with a machine translation is level 3: the machine's draft exists
  already, and checking it is the work. Tasks 2–5 are level 2: you write
  first, then you may ask an assistant to review it. The extra task is
  level 3.
- **Two checkpoints.** A TA signs **Checkpoint A** (after Task 2) and
  **Checkpoint B** (after Task 5). At each checkpoint the TA points at one
  line of your code, one row of a table or one line of a document, and
  asks what happens if you change it. Predict first, then try it.
- **Minimum for the checkpoint.** If you are short of time, finish the
  steps marked *Minimum* first. The project is due on Wednesday 30 December 2026, so the lab is smaller than usual, and Tasks 3b and 5 are work
  your group needs for the submission anyway.
- **Worked examples.** The lecture examples are in
  `lib/exercises/lecture_release.dart`, with their tests in
  `test/exercises/lecture_release_test.dart`: `pickPreferredLocale`
  chooses a language from the user's list of preferred languages, and
  `RoomCard` is a card that a screen reader reads as one button. Tasks 2
  and 3a are similar, not the same. Read the example, close it, then
  write your code.
- **Interface and tests, not code.** The `TODO(lab)` comments say *what*
  must be true, not *how*.
- **Exit task.** The lab ends with a short task on paper, with your laptop
  closed.
- **Stuck?** Read "If you are stuck" near the end of this file before you
  open anything else.

## Setup

Every `cd` below starts from the root of the course repository.

```bash
dart tool/start_lab.dart 14 ../mad-labs-UGR-XXXX-YY   # once: copies the starter into your lab repository
cd ../mad-labs-UGR-XXXX-YY/week14
flutter pub get                 # or: flutter pub get --offline
flutter gen-l10n                # regenerates lib/l10n/generated/ from the .arb files
flutter analyze --fatal-infos   # clean
flutter test                    # some tests fail until Tasks 1–4 are done
```

The generated `*.g.dart` and `*.freezed.dart` files are already in the
starter. Run `dart run build_runner build -d` only if you change a file
that has a `part '*.g.dart'` or `part '*.freezed.dart'` line.

Tasks 3b and 4 need an Android phone or emulator and the Android SDK.
If you have neither, read "Without an Android device" in Task 3b, and
do Task 4 with a classmate who has one.

Copy the prediction tables of this lab into one file, `predictions.md`.

## Tasks

### Task 1 — Translate, then compare with a machine translation

**AI-use level:** 0 — No AI for 1a: write your own translation. 3 —
Draft and verify for 1b–1d: the machine's draft is saved, and checking
it is the work.

`lib/l10n/app_am.arb` has every message except ten. They are the
messages in `app_en.arb` with these keys:

`navLostFound`, `eventsEmptyUpcoming`, `eventsFree`, `notesEmpty`,
`notesDeleted`, `notesCount`, `actionUndo`, `actionRetry`,
`settingsLanguageSystem`, `semanticEventCard`.

If Amharic is not your first language, work with a classmate who speaks
it: you translate together, and each of you writes your own table and
your own reasons.

**1a — Your translation (Minimum).** Read each message **and its
`description`** in `app_en.arb`: the description says where the text
appears and what it means. Translate the ten messages yourself, in a
file `TRANSLATION.md`, before you look at any machine translation. Keep
every placeholder name (`{title}`, `{count}`, …) exactly as it is in
English, and keep the plural structure
`{count, plural, =0{…} =1{…} other{…}}`.

**1b — Predict.** Open `lab/ai_answers/machine_translation.md`. It is a
machine translation of the same ten messages. Do not run anything yet.
Fill in the prediction column.

| Question | Prediction | What happened | Same? |
|---|---|---|---|
| If you paste the machine's ten lines into `app_am.arb`, does `flutter gen-l10n` accept them? If not, which line does it stop at? | | | |
| Then, does `flutter test test/l10n/localisation_test.dart` pass? If not, which test fails? | | | |
| Is the last sentence of the machine's answer true? | | | |

Then try it: paste the machine's lines into `app_am.arb` and run both
commands. If `flutter gen-l10n` stops, correct only the line it names,
and run both again. Fill in the "What happened" column, and undo the
paste.

**1c — Compare and choose (Minimum).** In `TRANSLATION.md`, make one row
for each message:

| Message | My translation | Machine translation | Meaning correct? | Natural? | Placeholders and plural kept? | I chose | Why | How I found the problem (tool, test or reading) |
|---|---|---|---|---|---|---|---|---|

Choose the better version for each message, or a mix of both, and give
the reason. "Natural" means: is it what an Amharic speaker would write
on a phone screen, and does it use the same words and the same form of
address as the rest of the app? If you have network access, you may also
compare with another assistant or a translation service; write which one,
and when.

**1d — Put it in the app (Minimum).** Put your chosen ten lines into
`app_am.arb`, run `flutter gen-l10n`, then:

```bash
flutter test test/l10n/localisation_test.dart
```

Run the app and choose Amharic in Settings → Language. Look for text
that is cut off or wraps badly (Amharic is longer in places), anything
still in English, and dates and numbers: do they follow the language?
Add two lines to `TRANSLATION.md`: one string you had to shorten or
rephrase, and why.

### Task 2 — The locale fallback, test first

**AI-use level:** 2 — Review. Write the tests and the function yourself;
then you may ask an assistant to review them.

**2a — Predict.** `app.dart` does not choose a fallback language yet.
Fill in the prediction column, then try it on the emulator (Settings →
System → Languages: add French and move it to the top). If you have no
emulator, run your tests from 2b instead and use the message they print.

| Question | Prediction | What you saw | Same? |
|---|---|---|---|
| Which language does the app show on a phone set to French? | | | |
| Why that one? | | | |

**2b — Tests first (Minimum).** `lib/l10n/locale_resolution.dart` gives
the function `resolveAppLocale` and, in its comment, the rules it must
follow. In the `TODO(lab)` slot of
`test/l10n/locale_resolution_test.dart`, write the tests that the
comment lists. Do **not** change `resolveAppLocale` yet. Run them:

```bash
flutter test test/l10n/locale_resolution_test.dart
```

They fail. Keep the failing output on screen or take a screenshot: you
show it at Checkpoint A.

**2c — Make them pass (Minimum).** Write the body of `resolveAppLocale`
so that your tests pass. Then use it in `lib/app.dart`, as the
`TODO(lab)` comment there says; the last, given test checks that line.
Check the app on the French emulator again, and choose English and then
Amharic in Settings → Language: the choice must still work.

**Checkpoint A (TA, Minimum: Tasks 1–2):**

1. Show `TRANSLATION.md`. The TA picks one row and asks why you chose
   that version and how you found any problem in the other. The TA may
   ask you to change that line in `app_am.arb` and show that
   `flutter gen-l10n` and the l10n tests still pass.
2. Show your Task 1b table, and the string you had to shorten.
3. Show the failing output of your Task 2b tests, then the tests
   passing. Show the app on a French device or emulator.
4. Explain why the fallback is needed although `supportedLocales`
   already lists English.

### Task 3 — Accessibility: one card, then your project

**AI-use level:** 2 — Review. Find the problems and write the fixes
yourself; then you may ask an assistant to review your table.

**3a — The event card (Minimum).** Fill in the prediction column first.

| Question | Prediction | What you saw | Same? |
|---|---|---|---|
| In `test/accessibility_test.dart`, which checks of the test "the card is announced as one labelled element" fail before your change? | | | |

Then run `flutter test test/accessibility_test.dart`, fill in the second
column, and change `lib/features/events/presentation/event_card.dart`
as its `TODO(lab)` comment says, until the tests pass. Compare your card
with `RoomCard` only after the tests pass.

**3b — Audit your project with TalkBack (Minimum).** Agree with your
group who audits which screens, so that together you cover the whole
app. Audit **two screens of your group's project**, and record every
problem in `ACCESSIBILITY.md` (a template is in the starter).

*Protocol.*

1. Turn on TalkBack: Settings → Accessibility → TalkBack. Swipe right to
   move to the next item, swipe left to go back, double-tap to activate.
   Learn to turn it off again before you start.
2. For each of your two screens, do the task a user does there (for
   example: open an item, fill in the form and save) **with your eyes
   closed or the screen turned away**, using only TalkBack. Then check
   the six points below.
3. Set the font size to the largest in Settings → Display (Android 14
   and later go up to 200 %), and go through both screens again.

| Check | What to look for |
|---|---|
| **Labels** | Every control is read with a name that says what it does, in the app's language. No "button" without a name, no file names, no English in the Amharic version. |
| **Focus order** | Swiping goes through the screen in reading order. Nothing important is skipped, and nothing is read twice. |
| **Contrast** | Text is readable on its background, in both themes. `textContrastGuideline` checks this. |
| **Touch targets** | Every tappable control is at least 48 × 48 dp. `androidTapTargetGuideline` checks this. |
| **Text scale 200 %** | No text is cut off or overlaps, and you can still finish the task. |
| **Colour** | Colour is never the only sign of a state (an error, a status, a choice). |

For each problem, record: the screen, the check, what goes wrong, who is
affected, the **severity**, and the fix.

| Severity | Meaning |
|---|---|
| **Blocks use** | The user cannot finish the task. |
| **Makes use harder** | The user can finish, with effort or with a guess. |
| **Minor** | The user notices, but it does not slow them down. |

Fix the **two most severe** problems in your project (through a pull
request in your group's repository), and check each fix again with
TalkBack. Write in the last column how you checked it.

*Without an Android device* (for example if you only have Chrome): add a
widget test for each of your two screens with the four `meetsGuideline`
checks and a `TextScaler.linear(2)` test, like
`test/accessibility_test.dart`. Record what they report in the table,
and write "not checked with TalkBack" in the last column. At the
checkpoint, ask a classmate to go through one screen with TalkBack on
their phone with you. The tests do not find a wrong label, a confusing
focus order or a missing piece of information, so say in the table which
checks you could not do.

### Task 4 — Flavours and a signed build

**AI-use level:** 2 — Review. You may ask an assistant to explain a
Gradle error; check every line it suggests against
`build.gradle.kts.flavours.example`.

**4a (Minimum).** Implement the three getters in
`lib/core/app_config.dart`, as the `TODO(lab)` comment says, until
`test/core/app_config_test.dart` passes. Run it once more with
`--dart-define=FLAVOUR=production`.

**4b (Minimum).** Copy `android/app/build.gradle.kts.flavours.example`
into `android/app/build.gradle.kts` (merging with what is there) and run:

```bash
flutter run --flavor development --dart-define=FLAVOUR=development
```

Check the launcher name and the banner.

**4c (Minimum).** Create a keystore outside the project folder, and
write `android/key.properties` from the example. Before you run
`git status`, fill in the prediction column.

| Question | Prediction | What you saw | Same? |
|---|---|---|---|
| Does `git status` list `android/key.properties`? | | | |
| Does it list a keystore file that you copy into `android/app/`? Which line of which `.gitignore` decides it? | | | |

Delete the copied keystore again, and build:

```bash
flutter build apk --release --flavor production --dart-define=FLAVOUR=production
```

Install the APK from `build/app/outputs/flutter-apk/` on a phone or
emulator and use the app. Then build the app bundle a store expects:

```bash
flutter build appbundle --release --flavor production \
  --dart-define=FLAVOUR=production \
  --obfuscate --split-debug-info=build/symbols
```

Your project's signed build for the final submission is made in the
same way, with your group's own keystore. Back it up in two places
before you tag `final`.

### Task 5 — Release checklist and privacy for your project

**AI-use level:** 2 — Review. Write both documents yourself from your
project's code; then you may ask an assistant to criticise them. Do not
paste your code or real user data into an assistant.

Write your own draft of each document in your lab folder. Then merge
the drafts of your group into one `RELEASE.md` and one `PRIVACY.md` in
the project repository: the final submission needs both.

**5a — Release checklist (Minimum).** Write `RELEASE.md` for **your
project**, following the headings in the starter file. It must be
specific to your app: your application id, your endpoints, your
permissions, your languages, and how your app reaches its users (a store
track, or a signed APK shared directly; see the notes, section 3).

**5b — Privacy policy and data-safety table (Minimum).** Fill in
`PRIVACY.md` (a template is in the starter) for **your project**. Work
from the code, not from memory:

1. List every permission in your `android/app/src/main/AndroidManifest.xml`.
2. List every field your app sends or stores off the phone: the map a
   repository writes to Firestore, the body of every POST or PUT, every
   file uploaded.
3. List what stays on the phone (local database, `shared_preferences`).
4. Fill in the table, one row for each kind of data, and write where in
   the code each row comes from.

If you find something the app does that you cannot explain to a user
(data that is never deleted, a field nobody needs), write it down as a
gap. Do not leave it out of the table.

**Checkpoint B (TA, Minimum: Tasks 3–5):**

1. Show `test/accessibility_test.dart` passing and your Task 3a table.
2. Show `ACCESSIBILITY.md`. The TA picks one row: show the problem with
   TalkBack (or your test), and the fix.
3. Show the signed app running from the APK and your Task 4c table.
   Explain what happens if the keystore is lost.
4. The TA picks one permission from your project's manifest or one field
   your project stores. Show the row of your data-safety table that
   covers it, and the line of code it comes from.
5. The TA reads your AI note.

### Task 6 — Extra task

**AI-use level:** 3 — Draft and verify.

Choose one:

- The event card's label no longer says that an event is free. Add it
  to the `semanticEventCard` message in both languages with an ICU
  `select` on a `String` placeholder (`{price, select, free{…} other{…}}`),
  and a test.
- Add a third language that you speak, for example Afaan Oromo or
  Tigrinya. Check first which of the Material and Cupertino delegates
  support it, and write down what you found.
- Right-to-left support: replace `left`/`right` padding with
  `start`/`end`, and check with `Directionality`.
- Generate app icons and a splash screen for all three flavours with
  `flutter_launcher_icons` and `flutter_native_splash`.

## If you are stuck

Try each level in order, and stop as soon as you can continue.

**Task 1 — `flutter gen-l10n` stops with an error**
1. *Question:* the error points at one character. Is that character
   inside `{ }`? What is the name of that placeholder in `app_en.arb`?
2. *Steps:* (1) read the line number and the `^` under the message; (2)
   compare each `{…}` with the English message; (3) compare the plural
   keywords (`=0`, `=1`, `other`) with the English message.
3. *Look at:* `notesCount` in `app_en.arb`. Which words inside the
   braces are Dart names that must stay in English?

**Task 2 — the tests**
1. *Question:* what does `resolveAppLocale(const Locale('fr'), supported)`
   have to return, according to the comment?
2. *Steps:* (1) one `test` per rule in the comment; (2) one `expect`
   per input; (3) for the widget test, copy the shape of "the app uses
   the requested locale" in `localisation_test.dart`, use `MaterialApp`
   instead of `localisedApp`, and add the callback.
3. *Completion:* fill in the blank.
   ```dart
   test('an unsupported language falls back to English', () {
     expect(
       resolveAppLocale(const Locale('fr', 'FR'), supported),
       ________________,
     );
   });
   ```

**Task 2 — the function**
1. *Question:* which part of a `Locale` must match, the language code or
   the whole locale? (`am_ET` must give `am`.)
2. *Steps:* (1) if there is a device locale, look at each supported
   locale; (2) return the first with the same language code; (3)
   otherwise return English.
3. *Look at:* `pickPreferredLocale` in the lecture example. It does the
   same for a list of locales.

**Task 3a — the semantics test still fails**
1. *Question:* which of the three checks fails: the label, "read twice",
   or the tap action?
2. *Steps:* (1) the label first; (2) then stop the children from being
   read again; (3) then give the node back its tap.
3. *Look at:* the comment above `Semantics` in `RoomCard`, and the
   `Semantics` constructor's `excludeSemantics` and `onTap` parameters.

**Task 5b — what counts as "collected"**
1. *Question:* does this piece of data leave the phone?
2. *Steps:* (1) open each repository; (2) find the method that writes
   (`add`, `set`, `post`, `put`, an upload); (3) list each key of the
   map it sends; (4) for each key, ask who can read it afterwards.
3. *Look at:* the notes, section 3, "Privacy policy and data safety",
   and its example for a library app.

## Exit task

At the end of the lab, close your laptop. The TA gives you one short
question on paper: a widget to check for accessibility and localisation
problems. It is like the tasks in this lab but not the same. You have
until the TA collects the papers. It is worth 2 of the 10 points and
shows you, and the instructor, what you can do without help.

## Rubric (10 points)

The TA records a level for each row and writes one "Next step" line for
you. Rows worth one point are marked 0 or 1.

| What is checked | Not yet | Working | Can explain and change it |
|---|---|---|---|
| **Checkpoint A: translation** — ten messages translated by you; `TRANSLATION.md` compares each with the machine version, with a choice, a reason and how each problem was found; Task 1b table; l10n tests pass; one row defended and changed | 0 | 1 | 2 |
| **Test written first and seen failing (show the TA)** — the Task 2b tests, then the fallback passing and used in `app.dart` | 0 | 1 | 1 |
| **Checkpoint B: accessibility** — the event card test passes; `ACCESSIBILITY.md` for two screens of your project, with at least three problems and a correct severity for each; the two most severe fixed and checked with TalkBack (or with tests, marked as such) | 0 | 1 | 2 |
| **Checkpoint B: signed build** — `app_config_test.dart` passes; the signed production APK installed and used; the keystore and `key.properties` not tracked; Task 4c table | 0 | 1 | 1 |
| **Checkpoint B: release documents** — `RELEASE.md` and `PRIVACY.md` specific to your project; the data-safety table covers the permission or field the TA picks, with the line of code; AI note | 0 | 1 | 2 |
| **Exit task** (marked 0–2 by the TA from the key) | | | |

*Next step (written by the TA):* ______________________________

## AI note

Add a file `AI_NOTE.md` with three lines. The TA reads it at
Checkpoint B.

1. Which task did you use an assistant or a translation service for (or
   "none")?
2. What did it get wrong, or what did you not understand?
3. What did you check yourself, and how?

## Submit

Lab work is individual. Push your lab work (with your tests),
`predictions.md`, `TRANSLATION.md`, `ACCESSIBILITY.md`, your drafts of
`RELEASE.md` and `PRIVACY.md`, and `AI_NOTE.md` to `week14/` of your lab
repository before the project deadline.

Make at least one commit for each required task, with the week and the
task in the message, for example `feat(week14): task 2 <what changed>`,
and push. Before the deadline, run `dart tool/check_lab_commits.dart
../mad-labs-UGR-XXXX-YY 14` from the root of the course repository. Your
work is collected from GitHub at the project deadline. A required task
without a commit costs 1 of the 10 rubric points (see
`guides/lab-repository.md`).

**The project itself is due on Wednesday 30 December 2026**: tag `final`, with
the signed build attached to the tag, and the group's `RELEASE.md`,
`PRIVACY.md` and accessibility audit in the repository (see
`project/milestones.md`, "Final submission").
