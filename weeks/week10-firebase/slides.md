---
marp: true
theme: course
title: "Week 10 — Firebase"
paginate: true
footer: "Mobile Applications Development · Week 10 · Betsegaw Lemma · AAU"
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Firebase

Authentication · Cloud Firestore · security rules

Week 10 · Mobile Applications Development
B.Sc. Computer Science · Addis Ababa University

---

## Lecture topics

0. Streams: a short revision
1. Backend-as-a-service, compared with a REST service
2. Configuring a project; the Emulator Suite
3. Authentication behind a repository
4. Routing on the authentication state
5. Cloud Firestore: data model, live streams, offline
6. Security rules: reading, testing, debugging
7. Testing the app without Firebase

---

## Streams: a short revision

```dart
// lab/solution/lib/exercises/stream_examples.dart
Future<int> sumStream(Stream<int> values) async {
  var total = 0;
  await for (final v in values) {
    total += v;
  }
  return total;
}

Stream<String> labels(Stream<int> values) => values.map((v) => 'T-$v');
```

- `Future<T>`: **one** value later · `Stream<T>`: **many** values over time
- `async*` + `yield` make a stream · `await for` reads it until it closes
- `map` changes each value as it arrives — `snapshots().map(...)` later does the same

---

<!-- _class: lead -->

# 1 · Backend-as-a-service

---

## Two ways to have a backend

| | REST service (week 9) | Firebase |
|---|---|---|
| who runs it | **you** | Google |
| data access | your endpoints | the client talks to the database |
| access control | code in your handlers | **security rules** |
| real-time | you add it | built in |
| offline | you build a cache | built in |
| queries | anything you write | limited; model for the query |
| lock-in | low | high |

---

## The decisive difference

> With Firebase there is **no server code of yours** between the app and the database.

- Anyone can run a modified client
- Therefore **security rules are the entire access-control layer**
- They are not a detail to add later

---

## What this course uses

- **Authentication** — email and password
- **Cloud Firestore** — documents, live updates
- **Storage** — files (week 11: photos)

Emulators: no project, no payment details
Real project: Auth and Firestore on **Spark** (free) · Storage needs **Blaze** (card)
Set-up steps: `weeks/week10-firebase/firebase/README.md`

---

<!-- _class: lead -->

# 2 · Configuration and emulators

---

## flutterfire configure

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id>
```

Writes `lib/firebase_options.dart` and the platform files.

```dart
// lab/solution/lib/main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();   // platform channels first
  await initialiseFirebase();
  runApp(const ProviderScope(child: CampusCompanionApp()));
}
```

The identifiers in `firebase_options.dart` are **not secrets** — every user's app contains them.
The **rules** protect the data.

---

## The Emulator Suite

```dart
// lab/solution/lib/core/firebase/firebase_bootstrap.dart
const useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');
…
await FirebaseAuth.instance.useAuthEmulator(host, 9099);
FirebaseFirestore.instance.useFirestoreEmulator(host, firestoreEmulatorPort); // 8081
await FirebaseStorage.instance.useStorageEmulator(host, 9199);
```

```bash
cd weeks/week10-firebase/firebase                         # from the repository root
firebase emulators:start --only auth,firestore,storage   # UI on :4000
flutter run --dart-define=USE_FIREBASE_EMULATOR=true     # second terminal, app folder
```

Firestore on **8081**: the REST backend already uses 8080

No internet · no billing · nobody breaks anyone else's data

---

<!-- _class: lead -->

# 3 · Authentication

---

## Behind a repository, as always

```dart
// lab/solution/lib/features/auth/data/auth_repository.dart
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> register({required String email, required String password,
                            required String displayName});
  Future<void> signOut();
}
```

`AppUser` is **our** model. Firebase's `User` never leaves the data layer.

---

## Codes → the app's own failures

```dart
// lab/solution/lib/exercises/lecture_firebase.dart (lecture example)
static GroupFailure fromFirebase(FirebaseException e) => switch (e.code) {
  'permission-denied' || 'unauthenticated' => const NotAllowed(
    'Only the organiser can change this group',
  ),
  'unavailable' || 'deadline-exceeded' => const NoConnection(
    'No connection to the server. Try again later.',
  ),
  'not-found' => const GroupGone('This group no longer exists'),
  _ => GroupError(e.code, e.message ?? 'Something went wrong'),
};
```

The lab maps the **authentication** codes in the same way.
Wrong password and unknown account give the **same** message — otherwise anyone can find out which emails have accounts.

---

## The state is a stream

```dart
// lab/solution/lib/features/auth/data/auth_repository.dart
@riverpod
Stream<AppUser?> authState(Ref ref) =>
    ref.watch(authRepositoryProvider).authStateChanges();
```

Emits on sign-in, sign-out and token refresh.
Every widget that watches it follows automatically.

---

<!-- _class: lead -->

# 4 · Routing on the authentication state

---

## The router watches the user

```dart
// lab/solution/lib/core/router/router.dart
@riverpod
GoRouter router(Ref ref) {
  final signedIn = ref.watch(authStateProvider).value != null;
  return createRouter(signedIn: signedIn);
}
```

`redirect` runs before every navigation and returns a new location or
`null`. You write it in the lab.

The sign-in screen does **not** navigate. The state changes; the redirect does the rest.

---

<!-- _class: pause -->

## What happens on sign-out?

The user is on `/lost-found/new` and taps **Sign out** in the drawer.

---

<!-- _class: lead -->

# 5 · Cloud Firestore

---

## Documents in collections

```
lost_found/                                   ← collection
  aX7f…  { title, description, status,        ← document (a map)
           authorUid, authorName, createdAt }
  bK92…  { … }
```

- No joins · no schema — the database stores whatever the **rules** allow
- **Model for the queries you need**
- Denormalise: the post stores `authorName`, so the list needs no second read
- Dates arrive as `Timestamp`, not `DateTime`

---

## Reading as a live stream

```dart
// lab/solution/lib/exercises/lecture_firebase.dart (lecture example)
Stream<List<StudyGroup>> watchUpcoming() {
  return _groups
      .orderBy('meetsAt')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
}
```

```dart
// lab/solution/lib/features/lost_found/data/lost_found_repository.dart
@riverpod
Stream<List<LostItem>> lostFoundItems(Ref ref) =>
    ref.watch(lostFoundRepositoryProvider).watchItems();
```

`snapshots()` emits now and on **every** change, from any device.
The UI already knows `AsyncValue`.

---

## Writing

```dart
// lab/solution/lib/exercises/lecture_firebase.dart (lecture example)
Future<String> create(StudyGroup group) => _run(() async {
  final ref = await _groups.add(_toMap(group));   // Firestore chooses the id
  return ref.id;
});

Future<void> close(String id) => _run(() async {
  await _groups.doc(id).update({'open': false});  // only this field changes
});
```

`delete()` removes a document. `_run` turns a `FirebaseException` into `GroupFailure`.

---

## Offline: what it means here

**Offline** = the phone cannot reach the Firestore **server** (in the lab: the emulator on your computer)

- Streams keep working from the **copy on the phone**
- A write appears on the screen **at once**
- `await add(...)` does **not** finish until the server confirms it
- When the connection returns, waiting writes are sent

After the `await`: check `mounted` before you use `context`.
In the lab you turn on aeroplane mode and watch it.

---

<!-- _class: lead -->

# 6 · Security rules

---

## The rules are the access control

```
// firebase/firestore.rules (excerpt)
function signedIn() {
  return request.auth != null;
}

match /lost_found/{itemId} {
  // Anyone signed in can read the board.
  allow read: if signedIn();
  // ... create, update and delete: lab 10, Task 5 ...
}

match /{document=**} {
  allow read, write: if false;
}
```

- `request.auth` — who asks (`null` when signed out)
- `resource.data` — the document as **stored**
- `request.resource.data` — the document as it will be **after the write**

---

## The board's rules, in words

- **create** — the new post names the signer as author, and is well formed
- **update** — the signer is the **stored** author, the author stays the same, still well formed
- **delete** — the signer is the stored author
- everything else is closed

Validation is repeated in the rules: anyone can run a modified app.
**Rules are not filters**: a query is rejected unless every document it could return is allowed.
An error in a condition counts as **denied**.

---

## Reading a rule: three steps

1. Find the `match` for the path and the `allow` line for the method
2. Write down the values: `request.auth.uid`, `resource.data`, `request.resource.data`
3. Check each part; all parts joined by `&&` must be true

Then the opposite question: which request **should** be denied but passes every part?

---

<!-- _class: pause -->

## Allowed or denied?

```
match /study_groups/{groupId} {
  allow update: if request.auth != null
    && request.auth.uid == request.resource.data.organiserUid;
}
```

Hana organises `study_groups/g1`.
Yonas sends an update to `g1` that sets `organiserUid` to his own uid.

---

## Test the rules

```js
// lab/starter/firebase/test/rules.test.js
test("a user cannot post in someone else's name", async () => {
  const db = testEnv.authenticatedContext('sara').firestore();
  await assertFails(setDoc(doc(db, 'lost_found/a'), item('abel')));
});
```

```bash
cd weeks/week10-firebase/lab/starter/firebase && npm install       # from the repository root
firebase emulators:exec --only firestore "npm test"            # your firestore.rules
firebase emulators:exec --only firestore "npm run test:weak"   # the same tests, weak.rules
```

You read the JavaScript; in the lab you add three tests of the same shape.
A test you write first must **fail** first.

---

## When a rule denies a request

1. **Read the code** — `permission-denied`: the request reached the server, a rule said no
2. **Emulator UI** → *Firestore* → *Requests* — the method, the path, the lines checked, the data
3. **Repeat it as a rules test** — the message names the lines: `false for 'create' @ L45`
4. **Decide** — the data is right: fix the rule · the data is wrong: fix the app
5. **Fix, then repeat** the tests and the request

---

<!-- _class: pause -->

## Which step tells you?

The app shows *You can only change your own posts*.

Is the network at fault? Which step tells you, and what do you do next?

---

<!-- _class: lead -->

# 7 · Testing without Firebase

---

## Fakes for the SDKs

```dart
// lab/solution/test/features/lost_found/lost_found_repository_test.dart
final firestore = FakeFirebaseFirestore();          // package: fake_cloud_firestore
final repo = FirestoreLostFoundRepository(firestore);

await repo.add(item());
expect((await firestore.collection('lost_found').get()).docs.single.data()['status'], 'lost');
```

```dart
// lab/solution/test/features/lost_found/lost_found_flow_test.dart
testWidgets('a signed-out user is redirected to sign in', (tester) async {
  await pumpApp(tester, initialLocation: Routes.lostFound);
  expect(find.byType(SignInScreen), findsOneWidget);
});
```

`firebase_auth_mocks` for Auth · a `FakeAuthRepository` stream for widget tests
Rules are tested separately — only the real engine can evaluate them

---

## Lab topics

1. Run the app against the emulators; create an account
2. Map Firebase authentication codes to `AppException`
3. Implement the Firestore repository; live updates; aeroplane mode and a waiting write
4. Redirect signed-out users to sign-in and back again
5. Judge `weak.rules`; write a rules test first; write the rules; follow the procedure when a rule denies a request
6. Your own design: comments on a post (`DESIGN.md`)
7. Extra task: sign in with Google, or a "my posts" filter

AI-use levels 2–3 (steps 5a and 5b are 1). Checkpoint A after Task 3, Checkpoint B after Task 6, then the exit task. **Milestone 2 is due at the end of week 10.**

---

## Before the next lecture

- Read *Permissions* on developer.android.com and the `permission_handler` README
- Bring a physical phone if you have one — week 11 uses the camera, location and sensors

---

<!-- _class: lead -->
<!-- _paginate: false -->

# Questions?

Notes, lab and quiz: github.com/betsegawlemma/mobile-application-development-course
