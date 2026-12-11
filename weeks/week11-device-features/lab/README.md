# Lab 11 — Camera, location and sensors

**Starter:** `lab/starter/` · **Solution:** `lab/solution/` appears in the repository after the lab week

## Goal

Lost-and-found posts can carry a photo and a place, and shaking the
phone refreshes the events feed. Every permission outcome is handled, so
a refusal never breaks the app, and a blocked permission offers the
system settings. You write the shake-detector test before the code,
find out when the sensor is really released, and design a small compass
yourself from an interface only.

## How this lab works

- **AI-use level.** Under each task heading you find its level (see
  `syllabus/policies.md`): **0** No AI, **1** Explain only, **2** Review,
  **3** Draft and verify. Most tasks are level 2: you write the code
  first, then you may ask an assistant to review it. Steps 2a and 2c are
  level 1: writing a test first and predicting what the app does are the
  skills that the exit task and the final exam check without an
  assistant.
- **One checkpoint.** The TAs hold the Milestone 2 oral checks in this
  lab, so there is only one checkpoint signed by a TA (**Checkpoint A**,
  after Task 6). Steps called **Self-check** are for you and your
  neighbour. At Checkpoint A the TA points at one line of your code and
  asks what happens if you remove it or change it. Predict first, then
  try it.
- **Minimum for the checkpoint.** If you are short of time, finish the
  steps marked *Minimum* first.
- **Worked examples.** `lib/exercises/lecture_device.dart` is the
  lecture example: a `FlipDetector` (the accelerometer, turned face
  down), `checkCamera` (the device first, then the permission, a result
  for each outcome) and a `CameraAccessCard` with an *Open settings*
  button. Its tests, with a fake permission service, are in
  `test/exercises/lecture_device_test.dart`. Each task is similar to one
  part of the example, but not the same. Read the example, close it,
  then write your code. Run it on a phone with
  `flutter run -t lib/exercises/lecture_device.dart`.
- **Interface and tests, not code.** The `TODO(lab)` comments say *what*
  must be true, not *how*. The tests are the specification.
- **Exit task.** The lab ends with a short task on paper, with your laptop
  closed.
- **Stuck?** Read "If you are stuck" near the end of this file before you
  open anything else.

## Setup

Every `cd` below starts from the root of the course repository. This lab needs the REST
backend (shake to refresh the events feed) and the Firebase emulators
(photos and places on lost-and-found posts) at the same time, so use three
terminals.

```bash
# Terminal 1 — the REST backend (port 8080)
cd backend
dart run bin/server.dart
```

```bash
# Terminal 2 — the Firebase emulators, including Storage (Firestore on 8081, UI on :4000)
cd weeks/week10-firebase/firebase
firebase emulators:start --only auth,firestore,storage
```

```bash
# Terminal 3 — the app
dart tool/start_lab.dart 11 ../mad-labs-UGR-XXXX-YY   # once: copies the starter into your lab repository
cd ../mad-labs-UGR-XXXX-YY/week11
flutter pub get                 # or: flutter pub get --offline
flutter analyze --fatal-infos   # clean
flutter test                    # some tests fail until the lab is done
flutter run --dart-define=USE_FIREBASE_EMULATOR=true
```

The generated `*.g.dart` files are already in the starter. Run
`dart run build_runner build -d` only if you change a file that has a
`part '*.g.dart'` line.

Run on a **physical phone** if you have one. Connect the phone to the
same Wi-Fi as your computer and pass your computer's address (find it
with `ip addr` on Linux, `ipconfig` on Windows, or `ipconfig getifaddr en0`
on macOS):

```bash
flutter run --dart-define=USE_FIREBASE_EMULATOR=true \
  --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.20 \
  --dart-define=API_URL=http://192.168.1.20:8080
```

On the Android emulator:

- *Extended controls* (`...`) → **Location** sets a position;
- *Extended controls* → **Camera** provides a simulated scene;
- *Extended controls* → **Virtual sensors** moves the accelerometer and
  the magnetometer (rotate the phone model with the mouse).

If an emulator or the backend does not start, see "Ports and emulators"
in [`guides/troubleshooting.md`](../../../guides/troubleshooting.md).

Already in the starter: the `PermissionService`, `LocationService` and
`PhotoService` interfaces, `PermissionBlockedException`, the `Place`
type, the `ShakeDetector` class with a first version of `start` that
reports every reading, `stop`, the events screen that starts and stops
the detector, the post form, and the tests for every task except the
test you write first and the compass test.

Copy the prediction tables of this lab into one file, `predictions.md`.

## Tasks

### Task 1 — Declare the permissions

**AI-use level:** 1 — Explain only. You may ask what an entry means; you
write the usage descriptions yourself.

1. **(Minimum)** In `android/app/src/main/AndroidManifest.xml`, find the
   `uses-permission` entries for the camera and location and the
   `uses-feature` entries with `required="false"`. Write in `NOTES.md`
   why `required="false"` matters.
2. **(Minimum)** In `ios/Runner/Info.plist`, rewrite the four usage
   descriptions in your own words. Each must say what the data is used
   for and how the user benefits.

### Task 2 — The shake detector

**AI-use level:** 1 — Explain only (each step below repeats its own level).

**2a — Red: a test before the code (Minimum).**

**AI-use level:** 1 — Explain only. Write the test yourself.

The starter's `start` in `lib/core/device/shake_detector.dart` reports
**every** reading as a shake. In the `TODO(lab)` slot of
`test/core/device/shake_detector_test.dart`, write the test *a reading
below the threshold does not trigger*: one reading whose magnitude is
just below the threshold of 18, then no shake. Use `detector()`,
`reading(...)` and `pumpEventQueue()` as the other tests in the file do.
Write it **before** you change `start`.

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| Run `flutter test test/core/device/shake_detector_test.dart`. Does your test fail? What are *Expected* and *Actual*, and why? | | | |

Keep the failing output on screen or take a screenshot: you show it at
Checkpoint A. A test that passes against the starter does not test the
threshold. (Did you forget `await pumpEventQueue()`?)

**2b — Green: implement `start` (Minimum).**

**AI-use level:** 2 — Review.

The requirement: for each reading, compute its magnitude
(√(x² + y² + z²)); ignore a reading below `threshold`; ignore a reading
that arrives within `cooldown` of the previous shake; otherwise remember
the time and call `onShake`. The time comes from `now()`, so the tests
can control it. The worked example is `FlipDetector.start`.

```bash
flutter test test/core/device/shake_detector_test.dart
```

Then run the app and shake the phone on the events feed (or move the
accelerometer quickly under *Virtual sensors*). A snackbar says the feed
is refreshing.

**2c — When is the sensor released? (Minimum)**

**AI-use level:** 1 — Explain only. Predict and explain yourself.

`EventsScreen` starts the detector in `initState` and calls `stop` in
`dispose`. A sensor that keeps running uses the battery. Add two lines
to `shake_detector.dart`: `debugPrint('shake detector started');` as
the first line of `start`, and `debugPrint('shake detector stopped');`
as the first line of `stop` (import `package:flutter/foundation.dart`).

Fill in the prediction column for every row **before** you run. Then
run the app from the terminal, start on the events feed, and watch the
terminal while you do each step.

| Step | Prediction: is "shake detector stopped" printed? | What you saw | Same? |
|---|---|---|---|
| You switch to the *Notes* tab. | | | |
| You go back to *Events* and open an event (tap a card). | | | |
| You press the home button, wait, and open the app again. | | | |
| You open *Profile*, sign in (or sign out), and go back to *Events*. | | | |

Then explain your results in `predictions.md`, using the
`StatefulShellRoute.indexedStack` in `lib/core/router/router.dart` and
the `router` provider in the same file. In one sentence: is the sensor
running while the feed is hidden? You may remove the two `debugPrint`
lines afterwards. Extra Task 7 stops the detector when the feed is
hidden.

### Task 3 — Location

**AI-use level:** 2 — Review.

**(Minimum)** Implement `current` in
`lib/core/device/location_service.dart` with the `geolocator` package.
The requirement:

| Situation | What `current()` does |
|---|---|
| Location is switched off for the device | throws `ValidationException('Turn on location on the device first')`, and asks for no permission |
| The app has not asked yet | asks for the permission, then continues as in the rows below |
| The user refused this time | throws `ValidationException('Location permission was refused')` |
| The user refused permanently ("don't ask again", or refused twice on Android 11 and later) | throws `PermissionBlockedException('Location is blocked for this app. Allow it in the system settings.')` |
| Allowed | takes one reading with medium accuracy and a time limit of 15 seconds, and returns a `Place` |

The worked example is `checkCamera`. The `geolocator` methods you need
are listed in the week 11 notes, §4.

Nothing in the app calls `current` yet: the form's *Use my location*
button does that after Task 5. Fill in the prediction column of this
table now; you test the paths on a device in Task 5.

| Path | Prediction: what does the user see? | What you saw | Same? |
|---|---|---|---|
| 1. Location switched off on the phone | | | |
| 2. Permission refused once | | | |
| 3. Refused again (or *Don't allow* in the app's settings), then tap again: does a dialog appear? | | | |
| 4. Everything allowed | | | |

### Task 4 — Photos

**AI-use level:** 2 — Review.

**4a (Minimum).** In `lib/features/lost_found/data/lost_found_repository.dart`,
a post with a photo must store the photo's URL. Upload the photo with
`photoServiceProvider` **before** you write the document, so that a
failed upload leaves no post behind.

**4b (Minimum).** Implement `upload` in `lib/core/device/photo_service.dart`:
store the file at `lost_found/<uid>/<milliseconds since 1970>.jpg` with
the content type `image/jpeg`, and return its download URL. The
`FirebaseStorage` reference API (`ref`, `putFile`, `SettableMetadata`,
`getDownloadURL`) is described in the notes, §3.

```bash
flutter test test/features/lost_found/post_with_photo_test.dart
```

Post an item with a photo, and check it in the Emulator UI under
*Storage*. Then fill in the prediction column, change the path in
`upload` to `lost_found/someone-else/...`, and post again.

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| What does the user see, and which line of `upload` produces that message? | | | |
| Is a post created on the board? Why, or why not? | | | |

Restore the path.

**4c — Show the photo safely (Minimum).** In
`lib/features/lost_found/presentation/lost_found_screen.dart`, the board
shows each photo with `Image.network`, but nothing handles a photo that
fails or is slow. The requirement: a photo that cannot be loaded shows
an icon in its place (the list keeps working and no error is reported),
and a small progress indicator fills the same 48 × 48 space while the
photo loads. The worked example is `ProfileAvatar` in the lecture
example (a round picture with initials, not a square photo with an
icon).

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| Before you change anything: run `flutter test test/features/lost_found/lost_found_photo_test.dart`. Does it fail, and what does the first error say? | | | |
| In the Emulator UI, delete the photo of one of your posts under *Storage*. What does the board show for that post, before and after your change? | | | |

Then change the screen until the test passes.

**Self-check 1:** show your neighbour a posted photo on the board.
Explain why `maxWidth` and `imageQuality` are set in `pick`, and
show a post whose photo is missing.

### Task 5 — Location on a post, and "Open settings"

**AI-use level:** 2 — Review.

**(Minimum)** Implement `_addLocation` in
`lib/features/lost_found/presentation/new_lost_item_screen.dart`. The
requirement:

1. `_locating` is true while the location is being read (the button
   shows a progress indicator);
2. a `Place` from `locationServiceProvider` is stored in `_place`;
3. an `AppException` shows its message in a snackbar, and the post can
   still be saved without a place;
4. a `PermissionBlockedException` shows its message in a snackbar with
   an action **Open settings** that calls `openSettings()` of
   `permissionServiceProvider`. Asking for the permission again would
   do nothing.

The tests in `test/features/lost_found/post_with_photo_test.dart` are
the contract. Read *a blocked location offers Open settings, which
opens them*: its fake permission service records the call, so the test
needs no phone. The worked example is `CameraAccessCard` (a button in a
card, not a snackbar action).

```bash
flutter test test/features/lost_found/post_with_photo_test.dart
```

Now test the four paths of the Task 3 table on the device and fill in
the last two columns. For path 3, block location for the app (refuse
twice, or *Settings* → *Apps* → *Campus Companion* → *Permissions* →
*Location* → *Don't allow*), tap *Use my location*, then *Open
settings*. Allow location there, go back to the app and tap *Use my
location* again.

**Self-check 2:** show your neighbour three of the four paths. Explain
why the device setting is checked before the permission.

### Task 6 — Your own design: a compass

**AI-use level:** 2 — Review. Make the decisions and write the code
yourself first; then you may ask an assistant to criticise them.

**(Minimum)** `lib/exercises/compass.dart` contains only an interface:

```dart
// weeks/week11-device-features/lab/starter/lib/exercises/compass.dart
abstract interface class CompassService {
  /// Headings in degrees clockwise from magnetic north: 0 is north, 90 is
  /// east, 180 is south, 270 is west. The sensor runs while someone
  /// listens; cancelling the subscription releases it.
  Stream<double> headings();
}
```

The requirement: a screen shows which way the top of the phone points,
as the nearest of the eight compass points and the degrees, for
example `E · 90°`. Write, with no further scaffold:

1. a class that implements `CompassService` with the magnetometer of
   `sensors_plus` (the package is already in `pubspec.yaml`; check its
   API in the package documentation). For a phone lying flat, the
   heading in degrees is `atan2(-x, y)` converted from radians and
   moved into the range 0–360;
2. a widget that shows the direction and gets its `CompassService` from
   outside, and a `main()` so that you can run it with
   `flutter run -t lib/exercises/compass.dart`;
3. in `test/exercises/compass_test.dart`, a fake `CompassService` and one
   widget test that sends a heading and checks the text.

Write two decisions with a reason each in `DECISIONS.md`. Choose from:
where the conversion from degrees to a compass point lives; how the
widget gets the service (constructor or provider); what the widget
shows before the first reading and when the phone has no
magnetometer; when the sensor subscription is cancelled. You defend one
decision at Checkpoint A.

<details><summary>Step-by-step help</summary>

1. Look at `ShakeDetector` and `FlipDetector`: where does each one get
   its stream, and how does a test give it a different one?
2. Write the conversion first, as a function you can test without a
   widget: `x` and `y` in, degrees out. Check it on paper: a phone
   whose top points north measures a positive `y` and `x` near 0.
3. Write the compass point as a second function: eight points, each
   covers 45°, and north covers 337.5° to 22.5°.
4. For the widget, compare `StreamBuilder` with a `StatefulWidget` that
   listens in `initState`. In which of them must you cancel the
   subscription yourself? Why should the stream not be created inside
   `build`?
5. For the fake, a `StreamController<double>` is enough: the test adds
   `90` and pumps.

</details>

**Checkpoint A (TA, Minimum: Tasks 1–6):**

1. Show your failing output from Task 2a, then the shake-detector tests
   passing. Explain what the threshold and the cool-down each prevent.
2. Show your Task 2c table. Explain one row with the
   `StatefulShellRoute.indexedStack` in `router.dart`.
3. Show three of the four location paths and the message for each.
4. Show a posted photo on the board and the message from the wrong
   storage path. Explain why the upload happens before the document is
   written. Show `lost_found_photo_test.dart` passing and say what the
   user saw before your Task 4c change.
5. Show `flutter test test/features/lost_found/post_with_photo_test.dart`
   passing and *Open settings* on the device.
6. **Defend one decision** from Task 6, and show your compass test
   passing. The TA may ask: *the compass widget is removed from the
   screen; what happens to the sensor in your design?*
7. The TA reads one row of `predictions.md` where your prediction was
   wrong, and asks what you understand now.
8. The TA reads your AI note.

### Task 7 — Extra task

**AI-use level:** 3 — Draft and verify.

Choose one:

- Stop the shake detector while the feed is hidden: when another tab is
  selected, or when the app is not in the foreground
  (`AppLifecycleListener`). Show with your Task 2c `debugPrint` lines
  that it works, and write one widget test.
- Use the `geocoding` package to turn the coordinates into an address
  and store it as `placeLabel` (fall back to the coordinates when
  geocoding fails or is offline).
- Add a "within 1 km" filter to the board, computing distances with
  `Geolocator.distanceBetween`, and say what it would cost in reads if
  the board had ten thousand posts.

## If you are stuck

Try each level in order, and stop as soon as you can continue.

**Task 2b — `start`**
1. *Question:* which two checks can each end the handling of one
   reading early, and in which order should they run?
2. *Steps:* (1) compute the magnitude with `sqrt` from `dart:math`;
   (2) return if it is below `threshold`; (3) read the time once with
   `now()`; (4) return if less than `cooldown` has passed since `_last`;
   (5) store the time in `_last` and call `onShake()`.
3. *Completion:* fill in the two blanks.
   ```dart
   _subscription = _events.listen((event) {
     final magnitude = sqrt(________________);
     if (magnitude < threshold) return;
     final at = now();
     if (________________) return;
     _last = at;
     onShake();
   });
   ```

**Task 3 — `current`**
1. *Question:* what can the user do about each row of the requirement
   table, and which exception tells the screen that?
2. *Steps:* (1) the device setting
   (`Geolocator.isLocationServiceEnabled()`); (2) the current
   permission, and a request only if it is `denied`; (3) the permanent
   refusal; (4) the refusal this time; (5) one reading with
   `LocationSettings`; (6) a `Place` from its latitude and longitude.
3. *Look at:* `checkCamera` in `lib/exercises/lecture_device.dart`: the
   same order, with a result instead of an exception.

**Task 4b — `upload`**
1. *Question:* which part of the path do the Storage rules compare with
   the signed-in user?
2. *Steps:* (1) build the file name from the time; (2) a reference to
   `lost_found/$uid/<name>`; (3) `putFile` with `SettableMetadata` and
   the content type; (4) return the download URL of the same reference.
3. *Completion:* fill in the two blanks.
   ```dart
   final name = '${DateTime.now().millisecondsSinceEpoch}.jpg';
   final ref = _storage.ref(________________);
   await ref.putFile(file, ________________);
   return await ref.getDownloadURL();
   ```

**Task 4c — the photo on the board**
1. *Question:* which two named parameters of `Image.network` are called
   instead of the picture, and when is each one called?
2. *Steps:* (1) add a builder that returns an icon when the image fails;
   (2) add a builder that returns the child when `progress` is `null`
   and a small `CircularProgressIndicator` of the same size otherwise;
   (3) run the test file.
3. *Look at:* `ProfileAvatar` in `lib/exercises/lecture_device.dart` and
   its test *ProfileAvatar shows the initials when the image fails*.

**Task 5 — `_addLocation`**
1. *Question:* why must the screen read `permissionServiceProvider` and
   `ScaffoldMessenger.of(context)` *before* the `await`?
2. *Steps:* (1) read the messenger and the permission service; (2) in a
   `try`, `await` the location and store it with `setState` if still
   `mounted`; (3) `on PermissionBlockedException` show a `SnackBar` with
   a `SnackBarAction`; (4) `on AppException` show the message;
   (5) `finally` set `_locating` back.
3. *Completion:* fill in the two blanks.
   ```dart
   } on PermissionBlockedException catch (e) {
     messenger.showSnackBar(
       SnackBar(
         content: Text(e.message),
         action: SnackBarAction(
           label: 'Open settings',
           onPressed: ________________,
         ),
       ),
     );
   } on ________________ catch (e) {
     messenger.showSnackBar(SnackBar(content: Text(e.message)));
   }
   ```

**Task 6 — the compass**
1. *Question:* which part of your code needs a phone, and which part can
   a test check with plain numbers?
2. *Steps:* open "Step-by-step help" under Task 6.
3. *Look at:* `FlipCounter` and its test *removing FlipCounter cancels
   its sensor subscription* in the lecture example: a widget that owns
   a sensor, and a test that sends readings through a
   `StreamController`.

## Exit task

At the end of the lab, close your laptop. The TA gives you one short
question on paper. It is like the tasks in this lab but not the same. You
have until the TA collects the papers. It is worth 2 of the 10 points and
shows you, and the instructor, what you can do without help.

## Rubric (10 points)

The TA records a level for the checkpoint and writes one "Next step"
line for you.

| What is checked | Not yet | Working | Can explain and change it |
|---|---|---|---|
| **Checkpoint A** — usage descriptions; shake detector; Task 2c table explained; three location paths; photo uploaded under the uid and the wrong-path error; a missing photo shows the fallback; location on a post with *Open settings*; compass with its test, one decision defended; a wrong prediction explained; AI note | 0 | 3 | 6 |
| **Test written first and seen failing (show the TA)** — the Task 2a test | 0 | 1 | 2 |
| **Exit task** (marked 0–2 by the TA from the key) | | | |

*Next step (written by the TA):* ______________________________

## AI note

Add a file `AI_NOTE.md` with three lines. The TA reads it at
Checkpoint A.

1. Which task did you use an assistant for (or "none")?
2. What did it get wrong, or what did you not understand?
3. What did you check yourself, and how?

## Reflection

Add a file `REFLECTION.md` with two lines. Write it alone.

1. One topic from weeks 9–11 that you can explain without an assistant.
2. One topic that you cannot explain yet, and whether you used an
   assistant in this lab.

## Submit

Lab work is individual. Push your lab work (with your tests), `NOTES.md`
(Task 1), `predictions.md`, `DECISIONS.md`, `AI_NOTE.md` and
`REFLECTION.md` to `week11/` of your lab repository by the start of the
next lab. Add two screenshots of the permission dialogs (location and
camera).

Make at least one commit for each required task, with the week and the
task in the message, for example `feat(week11): task 2 <what changed>`,
and push. Before the deadline, run `dart tool/check_lab_commits.dart
../mad-labs-UGR-XXXX-YY 11` from the root of the course repository. Your
work is collected from GitHub at the start of the next lab. A required
task without a commit costs 1 of the 10 rubric points (see
`guides/lab-repository.md`).
