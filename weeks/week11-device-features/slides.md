---
marp: true
theme: course
title: "Week 11 — Device features"
paginate: true
footer: "Mobile Applications Development · Week 11 · Betsegaw Lemma · AAU"
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Device features

Permissions · sensors · camera · location

Week 11 · Mobile Applications Development
B.Sc. Computer Science · Addis Ababa University

---

## Lecture topics

1. The permission model on Android and iOS
2. Sensors: streams, limits, cool-down, when they are released
3. Camera and photo library; uploading to Storage
4. Location: device setting versus app permission
5. Keeping plugins testable

---

<!-- _class: lead -->

# 1 · Permissions

---

## Two steps on Android, one on iOS

**Android**

1. **Declare** in `AndroidManifest.xml` — not declared, request fails silently
2. **Request at run time** for dangerous permissions (camera, location, microphone, contacts)

**iOS**

- The **usage description** in `Info.plist` is both the declaration and the sentence in the dialog
- Missing entry ⇒ the app **crashes** when the API is used

---

## The declarations

```xml

<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-feature android:name="android.hardware.camera" android:required="false"/>
```

```xml

<key>NSLocationWhenInUseUsageDescription</key>
<string>Campus Companion attaches the place where an item was lost or found,
only while you are using the app.</string>
```

Say **what** you do with the data and **why the user benefits**.
"We need your location" is rejected at review.

---

## Three outcomes, not two

```dart
// lab/starter/lib/core/device/permission_service.dart
enum PermissionOutcome {
  granted,            // allowed now or earlier
  denied,             // refused this time — asking again later is acceptable
  permanentlyDenied,  // "never ask again" — only the settings screen helps
}
```

After **permanentlyDenied**, calling `request` again does **nothing**.

⇒ explain the situation and offer **Open settings**:
`PermissionService.openSettings()` (it calls `openAppSettings()`)

A service signals this case with a `PermissionBlockedException`.

---

## Asking well

- **In context** — when the user just tried to do the thing
- **Explain first** if the reason is not obvious
- **Optional feature** — the post form works with or without photo and location
- **Ask for the least** — coarse location instead of fine, when it is enough

---

<!-- _class: lead -->

# 2 · Sensors

---

## A stream of readings

```dart
// lab/starter/lib/exercises/lecture_device.dart  (the lecture example)
void start() {
  debugPrint('flip detector started');
  _subscription = _events.listen((event) {
    final down = event.z < -limit;                 // face down: z ≈ -9.8
    if (down && !_faceDown) onFaceDown();          // only on the change
    _faceDown = down;
  });
}
```

`sensors_plus`: accelerometer, gyroscope, magnetometer — many events per second.
Raw readings are never used directly: a **limit** and a **memory** here;
a **threshold** and a **cool-down** for the lab's shake detector.

---

<!-- _class: pause -->

## How many times?

`limit` is 7. The detector receives these z readings:

`-9.8, -9.6, 0.3, 9.8, -9.7, -6.5`

How often is `onFaceDown` called? And without the line `_faceDown = down;`?

---

## Releasing it

```dart
// lab/starter/lib/exercises/lecture_device.dart
Future<void> stop() async {
  debugPrint('flip detector stopped');
  await _subscription?.cancel();
  _subscription = null;
}

@override
void dispose() {          // in FlipCounter, the widget that owns it
  _detector.stop();
  super.dispose();
}
```

A live subscription keeps the **sensor powered**.

`dispose` runs when the widget **leaves the tree** — not when it is hidden.
A tab of an `indexedStack` shell, a screen under a pushed route, an app in
the background: all still in the tree.

---

## Testable by construction

```dart
// lab/starter/lib/exercises/lecture_device.dart
FlipDetector({required this.onFaceDown, this.limit = 7,
              Stream<AccelerometerEvent>? events})   // ← injected
```

```dart
// lab/starter/test/exercises/lecture_device_test.dart
for (final value in [-9.8, -9.6, 0.3, 9.8, -9.7, -6.5]) {
  events.add(z(value));
}
await pumpEventQueue();      // without it, expect runs before the listener

expect(flips, 2);
```

No phone, no turning, no waiting.

---

<!-- _class: lead -->

# 3 · Camera and photos

---

## Picking

```dart
// lab/starter/lib/core/device/photo_service.dart
final picked = await _picker.pickImage(
  source: fromCamera ? ImageSource.camera : ImageSource.gallery,
  maxWidth: 1600,        // a phone photo is several megabytes
  imageQuality: 85,
);
return picked == null ? null : File(picked.path);
```

- `image_picker` asks for the permissions itself; a refusal is a `PlatformException`
- **Always resize before uploading** — mobile data costs money

---

## Uploading, and the rule that guards it

Three steps (you write them in lab Task 4b):

1. `FirebaseStorage.ref(path)` — a place in the bucket
2. `putFile(file, SettableMetadata(contentType: ...))` — send the file
3. `getDownloadURL()` — the URL to store and show

```
// weeks/week10-firebase/firebase/storage.rules
match /lost_found/{uid}/{fileName} {
  allow read:  if request.auth != null;
  allow write: if request.auth != null
    && request.auth.uid == uid
    && request.resource.size < 5 * 1024 * 1024
    && request.resource.contentType.matches('image/.*');
}
```

The path starts with the **uid**. Upload **before** writing the document.

---

## Showing a remote image

```dart
// lab/starter/lib/exercises/lecture_device.dart (ProfileAvatar)
return ClipOval(
  child: Image.network(
    url,
    width: size,
    height: size,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stack) => initials,
    loadingBuilder: (context, child, progress) =>
        progress == null ? child : initials,
  ),
);
```

Without `errorBuilder`: an error box (debug) or empty space (release),
and the user is **not told** that the photo failed. Lab Task 4c does the
same for the board's photos.

---

<!-- _class: lead -->

# 4 · Location

---

## Two different things

1. Location switched on **for the device**
2. Permission **for this app**

Asking for permission while location is off is pointless.

```dart
// lab/starter/lib/exercises/lecture_device.dart  (the same order, for the camera)
if (!deviceHasCamera) return CameraAccess.noCamera;
final outcome = await permissions.request(Permission.camera);
return switch (outcome) {
  PermissionOutcome.granted => CameraAccess.ready,
  PermissionOutcome.denied => CameraAccess.refused,
  PermissionOutcome.permanentlyDenied => CameraAccess.blocked,
};
```

---

## Getting a position with `geolocator`

- `isLocationServiceEnabled()` — the device setting
- `checkPermission()`, `requestPermission()` — `denied`, `deniedForever`, `whileInUse`, …
- `getCurrentPosition(locationSettings: LocationSettings(accuracy: …, timeLimit: …))`

Accuracy costs **time and battery**: `medium` (about 100 m) says which building.
Always set a **time limit**: indoors a fix may never arrive.

`getCurrentPosition` = one reading · `getPositionStream` = a subscription to cancel

---

## Privacy

- Ask **only** when the user asked for the feature
- Store **only what you need** — a rounded position is often enough
- Say clearly what it is for
- Background tracking needs another permission and a much stronger justification at review

> Location is personal data.

---

<!-- _class: pause -->

## What should the app do?

The user taps **Use my location**. Location is switched off on the phone.

Then they switch it on, tap again, and refuse the dialog **twice**.

---

<!-- _class: lead -->

# 5 · Keeping plugins testable

---

## Every plugin behind an interface

```
lib/core/device/
  permission_service.dart     PermissionService
  location_service.dart       LocationService  → Place
  photo_service.dart          PhotoService
  shake_detector.dart         takes its stream as a parameter
```

- plugins need a real device ⇒ tests would be impossible
- widgets stay free of plugin types
- a plugin can be replaced without touching a screen

Same reason as dio (week 9) and Firebase (week 10).

---

## A fake that records

```dart
// lab/starter/test/exercises/lecture_device_test.dart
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
```

The fake counts the calls: the test proves the button works, without a phone.

---

## The test that matters most

```dart
// lab/starter/test/features/lost_found/post_with_photo_test.dart
testWidgets('a refused location shows the reason and does not block the post',
    (tester) async {
  await pumpApp(tester, initialLocation: Routes.newLostItem, overrides: [
    ...signedInOverrides(firestore: firestore),
    locationServiceProvider.overrideWithValue(_RefusingLocationService()),
  ]);
  …
  expect(find.text('Location permission was refused'), findsOneWidget);
  // and the post is still created, without a place
});
```

> A refused permission must **degrade the feature**, not break the app.

---

## Lab topics

1. Declare the permissions; write good usage descriptions
2. The shake detector: a test first, then threshold and cool-down; when is it released?
3. The location service with all its outcomes
4. Attach a photo: pick, resize, upload to Storage, show it on the board
5. Attach a location to a post; offer *Open settings* when it is blocked
6. Your own design: a compass from its interface only
7. Extra task: stop the sensor while hidden, reverse geocoding, or a distance filter

One TA checkpoint after Task 6 (the TAs also hold the Milestone 2 oral checks).

---

## Before the next lecture

- Read *Integration testing* (docs.flutter.dev/testing/integration-tests)
- Make sure your project repository has a working GitHub Actions workflow

---

<!-- _class: lead -->
<!-- _paginate: false -->

# Questions?

Notes, lab and quiz: github.com/betsegawlemma/mobile-application-development-course
