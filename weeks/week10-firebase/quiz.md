# Week 10 quiz — self-check

Answer on paper, without running code and before you open the answers or
any tool. Then open each answer to check. Week 10 is examined in the
final exam. Item 15 is marked as an exam-style question: it has the form
of part E of the final exam (`syllabus/exams.md`).

**1.** Name two things a backend-as-a-service gives you that you would
have to build yourself with the week 9 REST server.

<details><summary>Answer</summary>
Any two of: authentication, real-time updates, offline caching, file
storage, hosting, push notifications, server operation and scaling.
</details>

**2.** Why are the values in `firebase_options.dart` not secrets, and
what actually protects the data?

<details><summary>Answer</summary>
They only identify the project to Firebase and are present in every
installed app. The security rules, evaluated on Google's servers,
control access.
</details>

**3.** What does `snapshots()` return, and how does it behave offline?

<details><summary>Answer</summary>
A `Stream` that emits the current documents immediately — from the local
cache when offline — and again on every change, from any device.
</details>

**4.** In a security rule, what is the difference between
`resource.data` and `request.resource.data`?

<details><summary>Answer</summary>
`resource.data` is the document as currently stored; `request.resource.data`
is the document the client is trying to write. Update rules usually need
both.
</details>

**5.** True or false: security rules filter a query so that a user sees
only the documents they are allowed to read.

<details><summary>Answer</summary>
False. Rules do not filter. If a query could return a document the user
may not read, the whole query is rejected; the query itself must be
narrow enough.
</details>

**6.** The form already checks that the title is not empty. Why repeat
that check in the rules?

<details><summary>Answer</summary>
The client cannot be trusted — anyone can run a modified app or call the
API directly. The rules are the only check that always runs.
</details>

**7.** Find the error:
```dart
Future<void> main() async {
  await Firebase.initializeApp();
  runApp(const MyApp());
}
```

<details><summary>Answer</summary>
Two answers are correct; either earns the mark.

- `WidgetsFlutterBinding.ensureInitialized()` is missing before
  `initializeApp`. Firebase uses platform channels, which are not ready
  before the binding is initialised.
- `initializeApp()` is called without `options:`. The course's
  projects have no `google-services.json`; the options come only from
  `lib/core/firebase/firebase_options.dart`, so the call needs
  `options: DefaultFirebaseOptions.currentPlatform` (and on web it
  always does).

The course's `main` and `initialiseFirebase` do both.
</details>

**8.** Why does the sign-in screen not call `context.go` after a
successful sign-in?

<details><summary>Answer</summary>
The auth state stream emits, the router provider rebuilds, and the
redirect sends the user to the page they wanted. Navigating manually as
well would fight with the redirect.
</details>

**9.** The board stores `authorName` in every post although the name is
also in the user's account. Why?

<details><summary>Answer</summary>
Firestore has no joins; denormalising avoids one extra read per row when
showing the list. The trade-off is that a renamed user leaves old posts
with the old name.
</details>

**10.** How can you test the lost-and-found screens without a Firebase
project?

<details><summary>Answer</summary>
Override the repositories with `FakeFirebaseFirestore`
(`fake_cloud_firestore`) and a fake `AuthRepository`; test the rules
separately against the Firestore emulator.
</details>

**11.** Trace the streams revision (`stream_examples.dart`). What does
each line give?

```dart
final a = await countdown(2).toList();
final b = await sumStream(countdown(3));
final c = await labels(Stream.fromIterable([7, 8])).first;
```

Then: a screen runs `await for (final list in _groups.snapshots()) { ... }`.
When does the loop end?

<details><summary>Answer</summary>
`a` is `[2, 1, 0]`; `b` is `6` (3 + 2 + 1 + 0); `c` is `'T-7'` (`first`
waits only for the first value). The loop over `snapshots()` does not end
while the screen listens: a Firestore query stream emits on every change
and is never closed by itself. That is why the app gives such streams to
a Riverpod provider instead of looping over them.
</details>

**12.** Evaluate this rule. A classmate wrote it for a `notices`
collection:

```
match /notices/{noticeId} {
  allow read: if request.auth != null;
  allow delete: if request.auth.uid == request.resource.data.ownerUid;
}
```

Sara owns `notices/n1` (`ownerUid` is Sara's uid) and deletes it. Is the
request allowed? Correct the rule.

<details><summary>Answer</summary>
Denied, although Sara is the owner. A delete has no document after the
write, so `request.resource` is `null`, `request.resource.data.ownerUid`
is an error, and an error counts as denied. Nobody can delete a notice.
The rule must read the stored document:
`allow delete: if request.auth != null && request.auth.uid == resource.data.ownerUid;`
(checked with the Firestore emulator).
</details>

**13.** Put these lines in order to make a rules test for the
`study_groups` rules: Hana's group `g1` is stored, and Yonas must not be
able to close it. One line is not needed.

```js
  const yonas = testEnv.authenticatedContext('yonas').firestore();
});
  await assertSucceeds(updateDoc(doc(yonas, 'study_groups/g1'), { open: false }));
test('only the organiser may close a group', async () => {
  });
  await assertFails(updateDoc(doc(yonas, 'study_groups/g1'), { open: false }));
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'study_groups/g1'), group('hana'));
```

<details><summary>Answer</summary>

```js
test('only the organiser may close a group', async () => {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'study_groups/g1'), group('hana'));
  });
  const yonas = testEnv.authenticatedContext('yonas').firestore();
  await assertFails(updateDoc(doc(yonas, 'study_groups/g1'), { open: false }));
});
```

The `assertSucceeds` line is not needed: it says the opposite of the
requirement. The stored group is written with the rules disabled,
because the test is about Yonas's update, not about creating the group.
</details>

**14.** A post on the board stores `authorName` and `authorUid`. Which
of these must the update rule compare with `resource.data`, and why is
comparing with `request.resource.data` alone not enough?

<details><summary>Answer</summary>
`authorUid`. The stored author (`resource.data.authorUid`) says who may
change the post. `request.resource.data` is what the client sends, so
any user could put their own uid there and pass a rule that checks only
the new data. `authorName` is a copy for display and decides nothing.
</details>

**15.** *(Exam-style question.)* These are the rules for
`study_groups`:

```
match /study_groups/{groupId} {
  allow read: if request.auth != null;
  allow create: if request.auth != null
    && request.resource.data.organiserUid == request.auth.uid;
  allow update, delete: if request.auth != null
    && request.auth.uid == resource.data.organiserUid;
}
```

Write two rules tests in the style of `rules.test.js`: one for a request
these rules allow, and one for a request they deny. You may use a helper
`group(uid)` that returns a valid group whose organiser is `uid`. Then
name one request these rules allow that a careful design would deny.

<details><summary>Answer</summary>

```js
test('a user can create a group in their own name', async () => {
  const hana = testEnv.authenticatedContext('hana').firestore();
  await assertSucceeds(setDoc(doc(hana, 'study_groups/g1'), group('hana')));
});

test('only the organiser may close a group', async () => {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'study_groups/g1'), group('hana'));
  });
  const yonas = testEnv.authenticatedContext('yonas').firestore();
  await assertFails(updateDoc(doc(yonas, 'study_groups/g1'), { open: false }));
});
```

Any other correct pair is accepted, for example a signed-out read that
fails. A request that should be denied: Hana updates her group and sets
`organiserUid` to Yonas's uid, or sets `topic` to `''` (nothing checks
the new data on update or the fields on create). Marking: one test with
`assertSucceeds` and one with `assertFails`, each with the right user;
the stored document written with the rules disabled when the test needs
one; one real gap named. Both tests were run against these rules with
the Firestore emulator.
</details>

## Questions from earlier weeks

**16.** (From week 9) A classmate's `_guard` is:

```dart
Future<T> _guard<T>(Future<T> Function() action) async {
  try {
    return action();
  } on FirebaseException catch (e) {
    throw GroupFailure.fromFirebase(e);
  }
}
```

A rule denies a write. What reaches the screen, and why?

<details><summary>Answer</summary>
The raw `FirebaseException`, not a `GroupFailure`. Without `await`,
`action()` returns its future at once and the function leaves the `try`
before the future fails, so the `on` clause never sees the error. Write
`return await action();`.
</details>

**17.** (From weeks 2 and 4) After `await repo.create(group);` a form
calls `Navigator.of(context).pop()`. The phone is offline, and the user
leaves the form before the write is confirmed. What must the code check
before it uses `context`, and why?

<details><summary>Answer</summary>
`if (!mounted) return;` (or `context.mounted`). The `await` finishes
only when the server confirms the write, which may be long after the
user left; by then the form's `context` belongs to a widget that is no
longer in the tree and must not be used.
</details>
