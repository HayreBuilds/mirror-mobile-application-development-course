# Week 11 quiz — self-check

Answer on paper, without running code and before you open the answers or
any tool. Then open each answer to check. Week 11 is examined in the
final exam. Item 15 is marked as an exam-style question: it has the form
of a part of the final exam (`syllabus/exams.md`).

**1.** On Android, what are the two steps needed before the camera can
be used, and what happens if you skip the first?

<details><summary>Answer</summary>
Declare `android.permission.CAMERA` in the manifest, and request it at
run time. Without the declaration the run-time request fails immediately
and no dialog is shown.
</details>

**2.** What happens on iOS if `NSCameraUsageDescription` is missing?

<details><summary>Answer</summary>
The app crashes the first time the camera API is used.
</details>

**3.** A user chose "don't ask again". What does calling `request()`
again do, and what should the app offer instead?

<details><summary>Answer</summary>
Nothing — it returns permanently denied without showing a dialog. The app
should explain the situation and offer a way to open the system settings
(`PermissionService.openSettings()`, which calls `openAppSettings()`).
</details>

**4.** Why does the shake detector need both a threshold and a
cool-down?

<details><summary>Answer</summary>
The threshold separates a deliberate shake from gravity and normal
movement; the cool-down prevents one shake — which produces many
readings — from firing the callback repeatedly.
</details>

**5.** What goes wrong if a sensor subscription is not cancelled in
`dispose`?

<details><summary>Answer</summary>
The sensor stays powered and the callback keeps running after the widget
is gone: battery drain and "setState called after dispose" errors. Note
that `dispose` itself runs only when the widget leaves the tree; a
hidden tab of an `indexedStack` shell is still in the tree.
</details>

**6.** Why upload the photo before creating the Firestore document?

<details><summary>Answer</summary>
If the upload fails after the document is written, the post exists
without its picture. Uploading first means a failure leaves nothing
behind.
</details>

**7.** Why must the storage path start with the user's uid?

<details><summary>Answer</summary>
The Storage rules allow a user to write only inside
`lost_found/<their uid>/`; any other path is rejected (Firebase Storage
reports the code `unauthorized`).
</details>

**8.** `Geolocator.isLocationServiceEnabled()` returns false. Is
requesting permission useful?

<details><summary>Answer</summary>
No. Location is switched off for the whole device; the user must turn it
on first, so that is what the message should say.
</details>

**9.** Find the error:
```dart
Image.network(item.photoUrl!)
```
inside a `ListView.builder`.

<details><summary>Answer</summary>
No `errorBuilder`. A broken or unreachable URL is reported as an error
in the console; in debug mode the image is replaced by an error box, and
in release mode its place stays empty. The rest of the list still works,
but there is no placeholder and the user is not told that the photo
failed. (No `loadingBuilder` or fixed size either, so the row can jump
when the image arrives.)
</details>

**10.** How can a location feature be tested without a device or a GPS
fix?

<details><summary>Answer</summary>
Put the plugin behind a `LocationService` interface and override the
provider with a fake that returns a fixed `Place` — or one that throws,
to test the refusal path.
</details>

**11.** Trace the lecture example's `FlipDetector` (`limit` is 7):

```dart
// weeks/week11-device-features/lab/starter/lib/exercises/lecture_device.dart
_subscription = _events.listen((event) {
  final down = event.z < -limit;
  if (down && !_faceDown) onFaceDown();
  _faceDown = down;
});
```

It receives the z readings `-8.0, -9.9, -6.0, -9.5, 9.8, -7.0`. How
often is `onFaceDown` called? After which readings?

<details><summary>Answer</summary>
Twice: after `-8.0` (face down, and `_faceDown` was false) and after
`-9.5` (face down again, because `-6.0` is not below -7 and set
`_faceDown` to false). `-9.9` is still face down: no call. `-7.0` is not
*below* -7 (`<`, not `<=`): no call.
</details>

**12.** Evaluate this test. A classmate wrote it for `FlipDetector`:

```dart
test('a phone lying face up does not fire', () {
  FlipDetector(onFaceDown: () => flips++, events: events.stream).start();
  events.add(z(9.8));
  expect(flips, 0);
});
```

It passes. Would it fail for a detector that calls `onFaceDown` on
**every** reading? What is missing?

<details><summary>Answer</summary>
No, it would still pass. A stream delivers its events later, not during
`add`, so the `expect` runs before the listener has seen the reading;
`flips` is 0 whatever the detector does. The test must be `async` and
`await pumpEventQueue();` before the `expect`. (Checked by running it
against a detector that fires on every reading.) The test also never
calls `stop()`.
</details>

**13.** Put these lines in order to make a widget test that checks the
*Open settings* button of the lecture example's `CameraAccessCard`. One
line is not needed.

```dart
A  await tester.tap(find.text('Open settings'));
B  expect(permissions.settingsOpened, 1);
C  final permissions = FakePermissionService(PermissionOutcome.permanentlyDenied);
D  await tester.tap(find.text('Check the camera'));
E  await tester.pumpWidget(MaterialApp(home: Scaffold(body: CameraAccessCard(permissions: permissions))));
F  await tester.pumpAndSettle();
G  await openAppSettings();
```

<details><summary>Answer</summary>
C, E, D, F, A, B. Line G is not needed: it would call the real plugin,
which is exactly what the fake replaces. Without F, the button is not
on the screen yet when A runs (the card shows it only after the check
has finished and the widget has rebuilt).
</details>

**14.** `EventsScreen` starts the shake detector in `initState` and
stops it in `dispose`. It is the first branch of a
`StatefulShellRoute.indexedStack`. The user switches to the *Notes* tab.
Is the sensor still running? Give the reason.

<details><summary>Answer</summary>
Yes. The `indexedStack` shell keeps every branch in the tree and only
hides the ones that are not selected, so `EventsScreen` is not disposed
and `stop` is not called. To stop the sensor while the feed is hidden,
the screen must react to the selected tab or to the app's lifecycle
(`AppLifecycleListener`), not only to `dispose`.
</details>

**15.** *(Exam-style question.)* A step counter screen shows the number
of steps from a pedometer plugin.

(a) Write an interface `StepService` with one member that the screen
needs. (b) Write a fake `StepService` that a widget test can use to send
three steps. (c) Why should the screen not call the plugin directly?

<details><summary>Answer</summary>
For example:

```dart
abstract interface class StepService {
  /// The total number of steps since the device started.
  Stream<int> steps();
}

class FakeStepService implements StepService {
  final controller = StreamController<int>();
  @override
  Stream<int> steps() => controller.stream;
}
// In the test: fake.controller..add(1)..add(2)..add(3); await tester.pump();
```

(c) The plugin needs a real device and sensor, so a widget test could
not run; behind an interface, a test passes the fake and controls the
readings, and the plugin can be replaced without changing the screen.
Accept any interface that returns a stream (or a future) of plain Dart
values, with no plugin types.
</details>

## Questions from earlier weeks

**16.** (From week 10) The `router` provider watches the authentication
state: when a user signs in, the provider builds a new `GoRouter`. What
happens to the `State` objects of the screens that were open, and what
would you expect to see if `EventsScreen` prints a line in `dispose`?

<details><summary>Answer</summary>
The new router builds a new navigator tree, so the old screens are
removed from the tree: their `dispose` runs and new `State` objects are
created for the screens that are shown next. The line from `dispose` is
printed when the user signs in (or out), and the line from `initState`
appears again when the events feed is built again.
</details>

**17.** (From week 2) In which `State` method do you start a stream
subscription, and in which do you cancel it? What error appears if the
listener calls `setState` after the widget was removed?

<details><summary>Answer</summary>
Start it in `initState` (it runs once, when the `State` is created) and
cancel it in `dispose` (it runs once, when the `State` is removed for
good). Calling `setState` after that raises the error "setState() called
after dispose()". Check `mounted` before `setState` in a callback that
can arrive late.
</details>
