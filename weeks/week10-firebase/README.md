# Week 10 — Firebase: authentication, Firestore, security rules

**Outline chapter:** 8 (Adding the Firebase and Firestore backend: what
they are; structuring and data modelling Cloud Firestore; Firebase
Authentication; Cloud Firestore security rules; configuring the project;
adding a database and implementing security).
**Slides:** https://betsegawlemma.github.io/mobile-application-development-course/week10/
**Lab:** [lab/README.md](lab/README.md) · **Quiz:** [quiz.md](quiz.md)
**Configuration and rules:** [`firebase/`](firebase/README.md)

## Learning outcomes

By the end of this week you can:

1. **Explain** what a backend-as-a-service provides and **compare** it
   with the REST service of week 9.
2. **Configure** a Firebase project with FlutterFire and **run** the app
   against the Emulator Suite.
3. **Implement** email-and-password authentication behind a repository,
   and **react** to the authentication state in routing and UI.
4. **Model** data for Cloud Firestore and **read** a collection as a live
   stream, including what happens while the phone is offline.
5. **Evaluate** a security rule for a given request, and **write and
   test** rules that enforce "only the author may change a post".

## Before the lecture

- Create a Google account if you do not have one (at no cost).
- Check that the tools from the week 9 "Before the next lab" checklist
  work: `node --version`, `java -version`, `firebase --version`.
- Read *Add Firebase to your Flutter app*:
  https://firebase.google.com/docs/flutter/setup
- Read *Cloud Firestore data model*:
  https://firebase.google.com/docs/firestore/data-model

---

## Streams: a short revision

Week 2 showed `Future` and `async`/`await`. This section revises
streams, because the authentication state and Firestore queries are the
first streams the app uses.

A `Future<T>` gives **one** value later. A `Stream<T>` gives **many**
values over time: sensor readings, messages, and every new state of a
Firestore query.

```dart
// weeks/week10-firebase/lab/solution/lib/exercises/stream_examples.dart
Stream<int> countdown(
  int from, {
  Duration interval = const Duration(milliseconds: 5),
}) async* {
  for (var i = from; i >= 0; i--) {
    await Future<void>.delayed(interval);
    yield i;
  }
}

Future<int> sumStream(Stream<int> values) async {
  var total = 0;
  await for (final v in values) {
    total += v;
  }
  return total;
}

Stream<String> labels(Stream<int> values) => values.map((v) => 'T-$v');
```

- A function marked `async*` returns a `Stream`. Each `yield` sends one
  value to the code that listens.
- `await for` waits for each value in turn and ends when the stream is
  closed. A Firestore query stream is never closed while you listen.
- `map` makes a new stream that changes each value as it arrives. In
  section 4, `snapshots().map(...)` does the same: each new snapshot of
  the database becomes a new list of objects for the screen.
- In the user interface, a Riverpod `Stream` provider turns a stream into
  an `AsyncValue`, which the screen shows as it does for a `Future`.
  Flutter also has `StreamBuilder`, which rebuilds a widget for each new
  value. Sensors in week 11 are streams too.

The tests in `test/exercises/stream_examples_test.dart` show what each
function produces.

---

## 1. Backend-as-a-service

### Why this matters
Week 9's backend is code you write, deploy and operate. For many apps
that is the right choice. For others — small teams, real-time features,
no server expertise — a backend-as-a-service gives authentication, a
database, file storage, push notifications and hosting without a server
to run. Both appear constantly in job advertisements; a graduate should
be able to work with either and to say why one fits a problem.

| | REST service (week 9) | Firebase (week 10) |
|---|---|---|
| Who runs it | you | Google |
| Data access | your endpoints | the client talks to the database directly |
| Access control | code in your handlers | **security rules** on the server |
| Real-time updates | polling, or WebSockets you add | built in (`snapshots()`) |
| Offline | you build a cache | built in |
| Queries | whatever you write | limited; the data model must match the queries |
| Cost | a server | a quota at no cost, then per operation |
| Lock-in | low | high |

The decisive difference: with Firebase **there is no server code of
yours between the app and the database**. Anyone can run a modified
client. Security rules are therefore not a detail — they are the entire
access-control layer.

### What the course uses
- **Authentication** — email and password, with no phone number needed.
- **Cloud Firestore** — a document database with live updates.
- **Storage** — files (week 11 attaches photos).

The **Firebase Emulator Suite** runs all three on your computer with no
project and no payment details, and it is what the labs use.

On a real project, Authentication and Firestore are free on the
**Spark** plan. Cloud Storage now needs the **Blaze** (pay-as-you-go)
plan, which asks for a payment card, so photos (week 11) use the Storage
emulator. [`firebase/README.md`](firebase/README.md) has the exact set-up
steps.

---

## 2. Configuring the project

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id>
```

This registers the app for each platform and writes
`lib/firebase_options.dart` with the project identifiers. Those values
are **not secrets** — they identify the project to Google's servers, and
every user's app contains them. What protects the data is the rules.

```dart
// weeks/week10-firebase/lab/solution/lib/main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();   // platform channels first
  await initialiseFirebase();
  runApp(const ProviderScope(child: CampusCompanionApp()));
}
```

### The Emulator Suite
The emulators run Authentication, Firestore and Storage on your machine.
They need no internet, no billing and no shared project, so a whole lab
can work offline and nobody can break anyone else's data.

```dart
// weeks/week10-firebase/lab/solution/lib/core/firebase/firebase_bootstrap.dart
const useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');

const emulatorHostOverride = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
const firestoreEmulatorPort = 8081;

if (!useEmulator) return;
final host = emulatorHostOverride.isNotEmpty
    ? emulatorHostOverride
    : !kIsWeb && Platform.isAndroid
    ? '10.0.2.2'
    : 'localhost';
await FirebaseAuth.instance.useAuthEmulator(host, 9099);
FirebaseFirestore.instance.useFirestoreEmulator(host, firestoreEmulatorPort);
await FirebaseStorage.instance.useStorageEmulator(host, 9199);
```

```bash
# from the repository root
cd weeks/week10-firebase/firebase
firebase emulators:start --only auth,firestore,storage   # UI on :4000
```

```bash
# in a second terminal, from the app folder
flutter run --dart-define=USE_FIREBASE_EMULATOR=true
```

The Firestore emulator uses port **8081**, not its usual 8080, because the
course REST backend already uses 8080 and the app needs both at once.
`firebase.json` sets `"host": "0.0.0.0"` for each emulator, so a physical
phone on the same Wi-Fi can reach them when you pass the computer's
address with `--dart-define=FIREBASE_EMULATOR_HOST=<your-ip>`.

---

## 3. Authentication

### Behind a repository, as always
```dart
// weeks/week10-firebase/lab/solution/lib/features/auth/data/auth_repository.dart
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> register({required String email, required String password, required String displayName});
  Future<void> signOut();
}
```

`AppUser` is the app's own model; Firebase's `User` never leaves the
data layer.

### Errors the UI can use
Firebase reports a problem as an exception with a `code`, such as
`invalid-email` or `network-request-failed`. As in week 9, the
repository turns each code into a case of the app's own `AppException`
family, with a message that tells the user what to do. In the lab you
write that mapping for the authentication codes.

The lecture example does the same for Firestore codes, with its own
sealed failure type:

```dart
// weeks/week10-firebase/lab/solution/lib/exercises/lecture_firebase.dart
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

Two codes can share one case (`||`), and `_` catches every code that has
no case of its own, so a new code from a later Firebase version still
becomes a failure the screen can show.

For sign-in, a wrong password and an unknown account must give the
**same** message. If the messages differ, anyone can find out which
email addresses have an account by trying them. Real products avoid
this small information leak.

### The authentication state is a stream
`authStateChanges()` emits on sign-in, sign-out and token refresh. As a
Riverpod stream provider, every widget that watches it follows:

```dart
// weeks/week10-firebase/lab/solution/lib/features/auth/data/auth_repository.dart
@riverpod
Stream<AppUser?> authState(Ref ref) => ref.watch(authRepositoryProvider).authStateChanges();
```

### Routing on the authentication state
```dart
// weeks/week10-firebase/lab/solution/lib/core/router/router.dart
@riverpod
GoRouter router(Ref ref) {
  final signedIn = ref.watch(authStateProvider).value != null;
  return createRouter(signedIn: signedIn);
}
```

The router provider watches the authentication state, so a new router is
built whenever the user signs in or out. `go_router` calls the `redirect`
function before every navigation. The function receives the location the
user asked for and returns either a different location or `null` (no
redirect). In the lab you write this function. It must:

- send a signed-out user who asks for a lost-and-found page to the
  sign-in screen, and remember the page they asked for;
- send a user who has just signed in to the page they asked for, or to
  the board if they asked for none.

The sign-in screen does not navigate after a successful sign-in: the
state changes, the provider rebuilds the router, and the redirect takes
the user where they were going. Signing out from anywhere sends them
back automatically.

---

## 4. Cloud Firestore

### The data model
Firestore stores **documents** (maps of fields) in **collections**.
Documents can contain sub-collections. There are no joins and no schema:
the database will store whatever the rules allow.

```
lost_found/                        (collection)
  aX7f…  { title, description, status, authorUid, authorName, createdAt, photoUrl? }
  bK92…  { … }
```

Model for the queries you need, not for normal form:

- **Denormalise**: the post stores `authorName` as well as `authorUid`,
  so the list does not need a second read per row.
- Keep documents small and lists short; a document is fetched whole.
- Sub-collections for one-to-many when the children are many or are read
  separately (comments on a post).
- Every query needs an index; simple ones are automatic, composite ones
  are proposed by an error message with a link.

Types on the wire differ from Dart: dates are `Timestamp`, so the
repository converts them, exactly as the DTO did for JSON.

### Reading as a live stream
The lecture example is a board of study groups, in the collection
`study_groups`. The lab's lost-and-found repository follows the same
pattern with its own collection, fields and order.

```dart
// weeks/week10-firebase/lab/solution/lib/exercises/lecture_firebase.dart
Stream<List<StudyGroup>> watchUpcoming() {
  return _groups
      .orderBy('meetsAt')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
}
```

`snapshots()` emits at once with the current data (from the copy on the
phone when it is offline) and again whenever anything in the query
changes, on any device. `map` turns each snapshot into a list of the
app's own objects, as in the streams revision. A Riverpod `Stream`
provider turns that into an `AsyncValue` the UI already knows how to
show:

```dart
// weeks/week10-firebase/lab/solution/lib/features/lost_found/data/lost_found_repository.dart
@riverpod
Stream<List<LostItem>> lostFoundItems(Ref ref) =>
    ref.watch(lostFoundRepositoryProvider).watchItems();
```

### Writing
```dart
// weeks/week10-firebase/lab/solution/lib/exercises/lecture_firebase.dart
Future<String> create(StudyGroup group) => _run(() async {
  final ref = await _groups.add(_toMap(group));
  return ref.id;
});

Future<void> close(String id) => _run(() async {
  await _groups.doc(id).update({'open': false});
});

Future<void> remove(String id) => _run(() async {
  await _groups.doc(id).delete();
});
```

`add` stores a new document and lets Firestore choose its id. `update`
changes only the fields you give and keeps the others. `delete` removes
the document. `_run` turns a `FirebaseException` into the example's own
failure type, as `_guard` did in week 9.

### What "offline" means here
Firestore keeps a copy of the data you have read on the phone, and
every write goes to that copy first. "Offline" means that the phone
cannot reach the Firestore server: in the labs, the emulator on your
computer; in a real app, Google's servers. While the phone is offline:

- the query streams keep working from the copy, and a new write appears
  on the screen at once;
- the write waits on the phone, and the future of `add`, `update` or
  `delete` does **not** complete until the server confirms the write;
- when the connection returns, the waiting writes are sent, and other
  devices see them.

So a screen that waits for `await add(...)` before it closes stays open
while the phone is offline. After the `await`, check `mounted` before
you use `context` (weeks 2 and 4): the user may have left the screen
while the write was waiting. In the lab you turn on aeroplane mode and
observe all of this.

---

---

## 5. Security rules

### Why this matters
There is no server of yours in front of the database. The rules *are*
the access control. A database left in "test mode" is open to the whole
internet, and this happens often enough that researchers regularly find
exposed apps this way.

A rules file has a `match` block for each path, and `allow` lines inside
it. Each `allow` line names one or more methods (`read`, `create`,
`update`, `delete`, or `write` for the last three) and a condition. A
request is allowed if at least one `allow` line for its path and method
is true. Nothing is allowed by default. This is the start of the
board's rules:

```
// weeks/week10-firebase/firebase/firestore.rules (excerpt)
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

What a rule can read:

- `request.auth` — who is asking: `null` when signed out, otherwise an
  object with the user's `uid`.
- `request.resource.data` — the document **as it will be after the
  write** (for `create` and `update`).
- `resource.data` — the document **as it is stored now** (for `read`,
  `update` and `delete`; it does not exist yet on `create`).

In words, the board needs these rules, and you write them in the lab:

- **create** — the new post names the signer as its author, and it is
  well formed (each field has the right type and size);
- **update** — the signer is the author of the stored post, the author
  stays the same, and the post is still well formed;
- **delete** — the signer is the author of the stored post;
- the last `match` closes every other path.

Key points:

- An update rule usually needs **both** `resource.data` and
  `request.resource.data`. A rule that checks only the new data lets a
  user take over someone else's document by writing their own uid into
  it.
- Rules are not filters: a query is rejected unless the rules allow
  every document it could return.
- Validation belongs here too. The client cannot be trusted, so the
  server checks the shape of what it is asked to store.
- An error inside a condition (for example `request.auth.uid` when
  `request.auth` is `null`) counts as *false*, so the request is denied.

### Reading a rule
To decide whether a request is allowed, follow the same steps each
time:

1. Find the `match` block for the path and the `allow` line for the
   method (`create`, `update`, `delete` or `read`).
2. Write down the values: who signs in (`request.auth.uid`), what is
   stored (`resource.data`), and what is being written
   (`request.resource.data`).
3. Check each part of the condition with those values. All parts joined
   by `&&` must be true.

Then ask the opposite question: which request *should* be denied, but
passes every part? That is how you find a weak rule. In the lab you
judge a classmate's `weak.rules` this way, then write a test for each
weakness you find.

### Testing the rules
Rules are code, and untested rules are usually wrong. The rules tests
run in JavaScript against the Firestore emulator. You read them; in the
lab you add three short tests in the same shape as the others.

```js
// weeks/week10-firebase/lab/starter/firebase/test/rules.test.js
test('a user cannot post in someone else\'s name', async () => {
  const db = testEnv.authenticatedContext('sara').firestore();
  await assertFails(setDoc(doc(db, 'lost_found/a'), item('abel')));
});
```

`authenticatedContext('sara')` acts as a signed-in user with uid
`sara`. `assertFails` passes when the rules deny the request;
`assertSucceeds` passes when they allow it.

```bash
# from the repository root
cd weeks/week10-firebase/lab/starter/firebase && npm install
firebase emulators:exec --only firestore "npm test"            # your firestore.rules
firebase emulators:exec --only firestore "npm run test:weak"   # the same tests, weak.rules
```

### When a rule denies a request
A rule that denies a request shows up in the app as a
`permission-denied` code, which `_guard` turns into a message such as
*You can only change your own posts*. Before you change the rules or the
app, find out whether the rules are wrong or the app sent the wrong
data. Follow these steps in order and write down what each one shows.

1. **Read the code.** The app shows the message that `_guard` made from
   `permission-denied`. On Android, the terminal where `flutter run`
   runs also shows a warning from Firestore that contains
   `PERMISSION_DENIED` and the path of the failed write. `permission-denied` means that the request reached the
   server and a rule said no: the connection and the app's code before
   the write worked.
2. **Find the request in the Emulator UI.** Open http://localhost:4000,
   then *Firestore* → *Requests*. Each request is listed with its
   method, its path and *allowed* or *denied*. Open the denied one: it
   shows the rules file with the lines that were checked, and the
   values of `request.auth` and `request.resource.data`.
3. **Repeat the request as a rules test.** Write a test with the same
   user, path and data, and run it with `npm test`. When `assertSucceeds`
   fails, the message names the `allow` lines that were tried, for
   example *PERMISSION_DENIED: false for 'create' @ L45* (line 45 of
   the rules file). When `assertFails` fails, the message is *Expected
   request to fail, but it succeeded.*
4. **Decide where the fault is.** If the data in step 2 is what the app
   should send, the rule is wrong: change the rule. If the data is wrong
   (another uid, a missing field, a string where a timestamp belongs),
   the app is wrong: read `_toMap` and the code that builds the object.
5. **Fix, then repeat.** Run the rules tests, then repeat the request in
   the app and check the *Requests* tab again.

---

## 6. Testing the app without Firebase

Two packages replace the SDKs in unit and widget tests:

- `fake_cloud_firestore` — an in-memory Firestore including `snapshots()`
  and queries;
- `firebase_auth_mocks` — a fake `FirebaseAuth`.

```dart
// weeks/week10-firebase/lab/solution/test/features/lost_found/lost_found_repository_test.dart
final firestore = FakeFirebaseFirestore();
final repo = FirestoreLostFoundRepository(firestore);

await repo.add(item());
final data = (await firestore.collection('lost_found').get()).docs.single.data();
expect(data['status'], 'lost');
```

For widget tests the app is given a `FakeAuthRepository` (a plain
stream) and a repository backed by `FakeFirebaseFirestore`, so the
redirect, the board and the post form can all be tested in milliseconds:

```dart
// weeks/week10-firebase/lab/solution/test/features/lost_found/lost_found_flow_test.dart
testWidgets('a signed-out user is redirected to sign in', (tester) async {
  await pumpApp(tester, initialLocation: Routes.lostFound);
  expect(find.byType(SignInScreen), findsOneWidget);
});
```

The rules are tested separately against the emulator, because only the
real rules engine can evaluate them.

---

## Common mistakes

1. **Leaving the database in test mode** — open to everyone. Deploy real
   rules before any real data exists.
2. **Thinking rules filter queries** — a query that could return a
   forbidden document is rejected entirely.
3. **Trusting the client** — validating only in Dart. Repeat the
   validation in the rules.
4. **Using `resource.data` where `request.resource.data` is meant** (or
   the reverse) in an update rule.
5. **Forgetting `WidgetsFlutterBinding.ensureInitialized()`** before
   `Firebase.initializeApp` — a platform-channel error at start-up.
6. **Navigating manually after sign-in** instead of letting the redirect
   do it — two screens fight over the stack.
7. **Storing `DateTime` and reading it back as `DateTime`** — Firestore
   returns `Timestamp`.
8. **Different error messages for "unknown email" and "wrong password"**
   — an information leak.
9. **Committing another project's `firebase_options.dart`** or a
   `google-services.json` you do not own.
10. **Expecting `await add(...)` to finish while the phone is offline** —
    the write is on the phone at once, but the future waits for the
    server. Check `mounted` after the `await`.
11. **Writing rules without a test that fails first** — a test that has
    never failed may not check what you think.

## Industry note

Firebase is common in start-ups and in internal tools because a small
team can build and release a complete product with it. The two things reviewers check
are the rules (tested, not "test mode") and whether the Firebase SDK
leaked into the UI layer. Notice that week 10 added a second, entirely
different backend to the same app without changing a single screen
outside the new feature: the repository pattern from week 5 is what made
that possible, and it is the answer to give when an interviewer asks why
it is worth the extra file.

## Before the next lecture

- Read *Permissions* on developer.android.com and the
  `permission_handler` README.
- Bring a physical phone if you have one: week 11 uses the camera,
  location and sensors.

## Further reading

- FlutterFire: https://firebase.google.com/docs/flutter
- Firestore data model: https://firebase.google.com/docs/firestore/data-model ·
  structuring data: https://firebase.google.com/docs/firestore/manage-data/structure-data
- Security rules: https://firebase.google.com/docs/rules ·
  testing them: https://firebase.google.com/docs/rules/unit-tests
- Emulator Suite: https://firebase.google.com/docs/emulator-suite
- Pricing (the Spark and Blaze plans): https://firebase.google.com/pricing

> **Optional / Advanced.** Sign-in with Google or phone number;
> `signInAnonymously` for a "try it first" experience; Cloud Functions
> for server-side logic (the paid Blaze plan, although its quota at no
> cost is large); `FirebaseFirestore.instance.settings` for cache size;
> transactions and batched writes for atomic multi-document changes.

## Key terms

All key terms of the course, in one list: [`guides/glossary.md`](../../guides/glossary.md).

- **backend-as-a-service (BaaS)** — a service that gives an app
  accounts, a database and file storage without a server of your own.
- **Emulator Suite** — programs that run Firebase Authentication,
  Firestore and Storage on your computer, with no project and no
  internet.
- **document** — one record in Firestore: a map of fields with an id.
- **collection** — a group of documents, such as `lost_found`.
- **sub-collection** — a collection that belongs to one document, such
  as the comments of one post.
- **denormalise** — store a copy of a value (such as the author's name)
  in each document that shows it, so a list needs no second read.
- **`Timestamp`** — Firestore's type for a point in time; the repository
  converts it to and from `DateTime`.
- **`snapshots()`** — the method that returns a query as a stream: the
  current documents at once, then a new list on every change.
- **offline** — the phone cannot reach the Firestore server; reads and
  writes use the copy on the phone until the connection returns.
- **pending write** — a write that is on the phone but not yet confirmed
  by the server.
- **security rule** — a condition on the server that allows or denies
  each read and write.
- **`request.auth`** — who sends the request; `null` when signed out.
- **`resource.data`** — the document as it is stored now.
- **`request.resource.data`** — the document as it will be after the
  write.
- **`permission-denied`** — the code Firestore reports when a rule
  denies a request.
- **redirect** — a function in `go_router` that runs before every
  navigation and can send the user to another location.
