# Week 11 — Device features: permissions, sensors, camera, location

**Outline:** the course objectives require using "the sensors available
on mobile devices to enhance user interaction and feedback". This week
covers that, plus the camera, location and the permission model they all
depend on.
**Slides:** https://betsegawlemma.github.io/mobile-application-development-course/week11/
**Lab:** [lab/README.md](lab/README.md) · **Quiz:** [quiz.md](quiz.md)

## Learning outcomes

By the end of this week you can:

1. **Declare** permissions in `AndroidManifest.xml` and `Info.plist`
   with usage descriptions that pass store review, and **handle** all
   three outcomes of a run-time request, including "never ask again".
2. **Read** a sensor stream, **process** it (threshold, cool-down), and
   **predict** when the widget that owns it releases it.
3. **Use** the camera and photo library, **upload** an image to Firebase
   Storage, and **display** a remote image safely.
4. **Obtain** the device's location, distinguishing the device setting
   from the app permission, and **degrade gracefully** when either is
   refused.
5. **Test** device features by keeping plugins behind service
   interfaces, with fakes and a test written before the code.

## Before the lecture

- Read *Permissions on Android*:
  https://developer.android.com/guide/topics/permissions/overview
- Skim the `permission_handler` README:
  https://pub.dev/packages/permission_handler
- Bring a physical phone if you have one; the emulator can simulate
  location and the camera, but a real device is more convincing.

---

## 1. The permission model

### Why this matters
Everything in this lecture is guarded by a permission. Getting
permissions wrong is the most common reason a feature "works on my
machine" and fails on a user's phone — or why an app is rejected by the
App Store.

### Two steps on Android, one on iOS
- **Declare** in `AndroidManifest.xml` what the app may ask for. Not
  declaring it means the request fails silently.
- **Request at run time** for "dangerous" permissions (camera,
  location, microphone, contacts). Android 6 (2015) and later show the
  dialog when you ask, not at install time.

```xml
<!-- weeks/week11-device-features/lab/starter/android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>

<!-- The app works without these, so they must not block installation. -->
<uses-feature android:name="android.hardware.camera" android:required="false"/>
```

On iOS there is no separate declaration: the **usage description** in
`Info.plist` is both the declaration and the sentence shown in the
dialog. A missing entry crashes the app the moment the API is used, and
vague text ("we need your location") is a common reason for review
rejection.

```xml
<!-- weeks/week11-device-features/lab/starter/ios/Runner/Info.plist -->
<key>NSLocationWhenInUseUsageDescription</key>
<string>Campus Companion attaches the place where an item was lost or found, only while you are using the app.</string>
```

Say **what** you do with the data and **why** the user benefits.

### Three outcomes, not two
```dart
// weeks/week11-device-features/lab/starter/lib/core/device/permission_service.dart
enum PermissionOutcome {
  granted,            // allowed now or earlier
  denied,             // refused this time; asking again later is acceptable
  permanentlyDenied,  // "never ask again", or a policy — only the settings screen helps
}
```

The third case is the one beginners forget: after it, calling `request`
again does nothing at all. The app must explain the situation and offer
a way to open the system settings. `PermissionService.openSettings()`
does that; it calls `openAppSettings()` from `permission_handler`. A
service that finds a permanently refused permission throws a
`PermissionBlockedException`, so the screen knows that a message alone
is not enough (§5).

### Good practice
- Ask **in context**, when the user has just tried to do the thing, not
  at start-up.
- Explain **before** the dialog if the reason is not obvious.
- Make the feature **optional**: the lab's post form works with or
  without a photo and a location.
- Ask for the least: coarse location rather than fine, when it is
  enough.

---

## 2. Sensors

`sensors_plus` exposes the accelerometer, gyroscope, magnetometer and
their user-acceleration variants as **streams**. They emit many events
per second, so raw readings are never used directly.

The lecture example turns accelerometer readings into one event: "the
phone was turned face down". Lying face up on a table, the phone
measures about +9.8 m/s² (gravity) on its z axis; face down, about
-9.8.

```dart
// weeks/week11-device-features/lab/starter/lib/exercises/lecture_device.dart
void start() {
  debugPrint('flip detector started');
  _subscription = _events.listen((event) {
    final down = event.z < -limit;
    if (down && !_faceDown) onFaceDown(); // only on the change to "down"
    _faceDown = down;
  });
}
```

Two ideas do the work. A **limit** (7 here) decides what counts as face
down, so that a phone held at an angle does not count. A **memory** of
the last state (`_faceDown`) makes one turn produce one call, although
the sensor reports "face down" many times per second. The lab's shake
detector needs the same two ideas in another form: a **threshold** on
the size of the reading (well above gravity) and a **cool-down** in time
after each shake.

```dart
Future<void> stop() async {
  debugPrint('flip detector stopped');
  await _subscription?.cancel();
  _subscription = null;
}
```

A sensor subscription keeps the sensor powered, so the widget that owns
it cancels it in `dispose`. But `dispose` runs only when the widget is
**removed** from the tree, and that is not the same as "not visible".
In Campus Companion, `EventsScreen` starts the shake detector and stops
it in `dispose`. It is a branch of the `StatefulShellRoute.indexedStack`
in `router.dart`, and that shell keeps every branch alive while another
tab is shown. Pushing a route on top of it, or putting the app in the
background, does not remove it either. So the sensor keeps running
while the feed is hidden. Lab Task 2c lets you find out when `dispose`
does run. To stop a sensor while the app is in the background, listen to
the app's lifecycle (`AppLifecycleListener`).

The detector takes its event stream as a parameter, so a test feeds it
readings without moving anything:

```dart
// weeks/week11-device-features/lab/starter/test/exercises/lecture_device_test.dart
test('face up in between makes the next turn fire again', () async {
  final d = detector();
  for (final value in [-9.8, -9.6, 0.3, 9.8, -9.7, -6.5]) {
    events.add(z(value));
  }
  await pumpEventQueue();

  expect(flips, 2);
  await d.stop();
});
```

`await pumpEventQueue()` matters: a stream delivers its events later,
not during `add`. Without it, the `expect` runs before the listener has
seen a reading, and the test passes whatever the detector does.

---

## 3. Camera and photo library

`image_picker` opens the system camera or gallery and returns a file. It
requests the permissions itself; a refusal arrives as a
`PlatformException`.

```dart
// weeks/week11-device-features/lab/starter/lib/core/device/photo_service.dart
final picked = await _picker.pickImage(
  source: fromCamera ? ImageSource.camera : ImageSource.gallery,
  maxWidth: 1600,        // a modern phone photo is several megabytes
  imageQuality: 85,
);
return picked == null ? null : File(picked.path);
```

Always resize before uploading. A 12-megapixel photo costs the user
money and time on a mobile connection; 1600 px wide at 85 % quality is
indistinguishable in a list.

### Uploading to Firebase Storage

An upload has three steps. `FirebaseStorage.ref(path)` gives a
reference to a place in the bucket. `putFile(file, metadata)` sends the
file; the metadata (`SettableMetadata(contentType: ...)`) says what kind
of file it is. `getDownloadURL()` on the same reference returns the URL
that the app stores in Firestore and shows with `Image.network`. You
write this in lab Task 4b.

The path **starts with the uid** because the Storage rules only allow a
user to write inside their own folder:

```
// weeks/week10-firebase/firebase/storage.rules
match /lost_found/{uid}/{fileName} {
  allow read: if request.auth != null;
  allow write: if request.auth != null
    && request.auth.uid == uid
    && request.resource.size < 5 * 1024 * 1024
    && request.resource.contentType.matches('image/.*');
}
```

Upload **before** writing the document, so a failed upload does not
leave a post without its picture.

### Showing a remote image

A remote image can fail (a broken link, no connection, a deleted file)
or be slow. `Image.network` takes two builders for this. `errorBuilder`
is called instead of reporting an error, and returns what to show in
place of the picture. `loadingBuilder` is called for every chunk of the
download; `progress` is `null` once the image has loaded. The lecture
example uses both for a round profile picture with the person's
initials as the fallback:

```dart
// weeks/week11-device-features/lab/starter/lib/exercises/lecture_device.dart
final initials = CircleAvatar(radius: size / 2, child: Text(_initials));
return ClipOval(
  child: Image.network(
    url,
    width: size,
    height: size,
    fit: BoxFit.cover,
    // Called instead of reporting an error when the image fails.
    errorBuilder: (context, error, stack) => initials,
    // Called for every chunk; progress is null once it has loaded.
    loadingBuilder: (context, child, progress) =>
        progress == null ? child : initials,
  ),
);
```

Without `errorBuilder`, a broken URL is reported as an error in the
console; in debug mode the image is replaced by an error box, and in
release mode its place stays empty. The rest of the list still works,
but the user sees no placeholder and is not told that the photo failed.
A fixed `width` and `height` keep the row from changing size when the
picture arrives. In a widget test every HTTP request answers 400, so a
test can check the fallback without a server (see
`test/exercises/lecture_device_test.dart`). You do the same for the
photos on the lost-and-found board in lab Task 4c.

> **Optional / Advanced.** `cached_network_image` for disk caching and
> placeholders; the `camera` package for a preview inside your own UI;
> compressing further with `flutter_image_compress`.

---

## 4. Location

Two separate things must both be true: **location is switched on for the
device**, and **this app has permission**. Checking them in that order
produces messages the user can act on: asking for permission while
location is off is pointless.

The lecture example follows the same order for the camera, and returns
a value for each outcome:

```dart
// weeks/week11-device-features/lab/starter/lib/exercises/lecture_device.dart
Future<CameraAccess> checkCamera({
  required bool deviceHasCamera,
  required PermissionService permissions,
}) async {
  if (!deviceHasCamera) return CameraAccess.noCamera;
  final outcome = await permissions.request(Permission.camera);
  return switch (outcome) {
    PermissionOutcome.granted => CameraAccess.ready,
    PermissionOutcome.denied => CameraAccess.refused,
    PermissionOutcome.permanentlyDenied => CameraAccess.blocked,
  };
}
```

For location, `geolocator` has its own methods, which you use in lab
Task 3:

- `Geolocator.isLocationServiceEnabled()` — is location switched on for
  the device?
- `Geolocator.checkPermission()` and `Geolocator.requestPermission()` —
  the app's permission, as a `LocationPermission`: `denied`,
  `deniedForever`, `whileInUse`, `always` (or `unableToDetermine`);
- `Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: ..., timeLimit: ...))`
  — one reading, as a `Position` with `latitude` and `longitude`.

- Accuracy costs time and battery. `medium` (about 100 m) is enough to
  say where on campus something was found; `best` can take many seconds
  indoors.
- Always set a `timeLimit`. A phone indoors may never get a fix.
- `getCurrentPosition` is one reading; `getPositionStream` follows the
  user and must be cancelled like any other subscription.
- Latitude and longitude alone are not friendly. The `geocoding`
  package turns them into an address, and the domain type keeps both:

```dart
// weeks/week11-device-features/lab/starter/lib/core/device/location_service.dart
class Place {
  const Place({required this.latitude, required this.longitude, this.label});
  String get coordinates => '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  @override
  String toString() => label ?? coordinates;
}
```

**Privacy.** Location is personal data. Ask only when the user asks for
the feature, store only what you need (a rounded position is often
enough), say clearly what it is for, and never track in the background
unless the product genuinely requires it — that needs an extra
permission and a much stronger justification at review.

---

## 5. Keeping plugins testable

Every plugin of week 11 sits behind an interface in `lib/core/device/`:
`PermissionService`, `LocationService`, `PhotoService`, and
`ShakeDetector` which takes its stream as a parameter. The reasons are
the same as for dio and Firebase:

- plugins need a real device, so tests would be impossible;
- the widgets stay free of plugin types;
- a plugin can be replaced without touching a screen.

A fake implements the same interface and records what the code asked
for. The lecture example's card offers *Open settings* when the camera
is blocked; its test checks that tapping it calls `openSettings()`,
without a phone:

```dart
// weeks/week11-device-features/lab/starter/test/exercises/lecture_device_test.dart
class FakePermissionService implements PermissionService {
  FakePermissionService(this.outcome);

  final PermissionOutcome outcome;
  final List<Permission> requested = [];
  int settingsOpened = 0;

  @override
  Future<PermissionOutcome> request(Permission permission) async {
    requested.add(permission);
    return outcome;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

testWidgets('a blocked camera offers Open settings, which opens them', (
  tester,
) async {
  final permissions = FakePermissionService(
    PermissionOutcome.permanentlyDenied,
  );
  await pumpCard(tester, permissions);

  await tester.tap(find.text('Check the camera'));
  await tester.pumpAndSettle();
  expect(find.text('The camera is blocked for this app.'), findsOneWidget);

  await tester.tap(find.text('Open settings'));
  await tester.pump();

  expect(permissions.settingsOpened, 1);
});
```

The app's tests do the same for location: `post_with_photo_test.dart`
replaces `locationServiceProvider` with a fake that refuses, and checks
that the post is still created.

Those tests encode the rule that matters: **a refused permission
must degrade the feature, not break the app.**

---

## Common mistakes

1. **Declaring a permission but never requesting it** at run time on
   Android — the call fails with no dialog.
2. **A missing `Info.plist` usage description** — the app crashes on
   iOS the first time the API is used.
3. **Ignoring "permanently denied"** — the app asks forever and nothing
   happens. Offer the settings screen.
4. **Asking for everything at start-up** — users refuse; ask in context.
5. **Not cancelling a sensor or location subscription** — battery drain
   and "setState after dispose".
6. **Assuming `dispose` runs when a screen is hidden** — a branch of an
   `indexedStack` shell, a screen under a pushed route and an app in the
   background are all still in the tree; the sensor keeps running.
7. **Using raw sensor values** without a threshold or cool-down.
8. **Uploading a full-size photo** — slow and expensive on mobile data.
9. **A storage path that does not start with the uid** — the rules
   reject the upload (`unauthorized`).
10. **`Image.network` without an `errorBuilder`** — a broken URL shows
    an error box (debug) or empty space (release), and the user is not
    told that the photo failed.
11. **Requiring a permission for the app to work at all** when the
    feature could be optional.
12. **A test without `await pumpEventQueue()`** after adding a reading
    to a stream — the `expect` runs before the listener, and the test
    passes whatever the code does.

## Industry note

App-store review reads your permission strings. "We need your camera" is
rejected; "so you can photograph a lost item" is not. Reviewers also
check that the app still works when everything is refused — a common
automated test. In code review, the two things looked for are release
of subscriptions (`dispose`) and a plugin boundary that keeps the UI
testable. Both are in the week 11 lab.

## Further reading

- Android permissions: https://developer.android.com/guide/topics/permissions/overview
- iOS usage descriptions: https://developer.apple.com/documentation/bundleresources/protected-resources
- `permission_handler`: https://pub.dev/packages/permission_handler
- `sensors_plus`: https://pub.dev/packages/sensors_plus
- `image_picker`: https://pub.dev/packages/image_picker ·
  Firebase Storage: https://firebase.google.com/docs/storage/flutter/start
- `geolocator`: https://pub.dev/packages/geolocator

## Key terms

All key terms of the course, in one list: [`guides/glossary.md`](../../guides/glossary.md).

- **permission** — the user's consent for an app to use protected data
  or hardware, such as the camera or location.
- **run-time permission** — a permission that Android asks for in a
  dialog while the app runs, not at installation.
- **usage description** — the sentence in `Info.plist` that iOS shows in
  the permission dialog; without it the app crashes.
- **permanently denied** — the user chose "don't ask again"; a new
  request shows no dialog, and only the system settings can change it.
- **`PermissionBlockedException`** — the app's exception for a
  permanently refused permission; the screen answers it with *Open
  settings*.
- **sensor stream** — a `Stream` of readings from a sensor, many per
  second.
- **accelerometer** — the sensor that measures acceleration on three
  axes, including gravity (about 9.8 m/s²).
- **magnetometer** — the sensor that measures the magnetic field on
  three axes; a compass is computed from it.
- **magnitude** — the length of a reading as a vector,
  √(x² + y² + z²).
- **threshold** — the value a reading must reach before it counts.
- **cool-down** — a time after an event during which new readings are
  ignored, so that one shake gives one event.
- **`StatefulShellRoute.indexedStack`** — the `go_router` shell that
  keeps every branch in the tree, hidden or shown.
- **`AppLifecycleListener`** — a Flutter class that reports when the app
  goes to the background and comes back.
- **Firebase Storage** — the Firebase service that stores files such as
  photos.
- **download URL** — the address that Firebase Storage gives for a file;
  the app stores it and shows the image from it.
- **location service** — the device-wide setting that switches location
  on or off, separate from the app's permission.
- **fake** — a class that implements an interface for tests, with fixed
  answers and a record of the calls.
