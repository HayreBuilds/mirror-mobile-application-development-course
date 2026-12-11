# Lab 10 — Firebase: accounts and a shared board

**Starter:** `lab/starter/` · **Solution:** `lab/solution/` appears in the repository after the lab week ·
**Rules and configuration:** [`weeks/week10-firebase/firebase/`](../firebase/README.md)

## Goal

Campus Companion gets real accounts and a shared lost-and-found board:
anyone signed in can read it, anyone can post, and only the author can
change or delete a post. The server enforces this with security rules,
not the app. You map authentication errors, write the Firestore
repository, watch a write wait while the phone is offline, judge a weak
set of rules, write a rules test before the rules, follow a fixed
procedure when a rule denies a request, and design the data and rules
for comments on a post.

## How this lab works

- **AI-use level.** Under each task heading you find its level (see
  `syllabus/policies.md`): **0** No AI, **1** Explain only, **2** Review,
  **3** Draft and verify. Most tasks are level 2: you write the code
  first, then you may ask an assistant to review it. Steps 5a and 5b are
  level 1: reading a rule and deciding what it allows is the skill that
  the exit task and the final exam check without an assistant.
- **Two checkpoints.** A TA signs **Checkpoint A** (after Task 3) and
  **Checkpoint B** (after Task 6). At each checkpoint the TA points at one
  line of your code or your rules and asks what happens if you remove it
  or change it. Predict first, then try it.
- **Minimum for the checkpoint.** If you are short of time, finish the
  steps marked *Minimum* first.
- **Worked examples.** The lecture example is a study-groups board on
  Firestore: `lib/exercises/lecture_firebase.dart` (a live query, three
  writes, and a `switch` that turns Firestore error codes into the app's
  own failure type). Its tests are in
  `test/exercises/lecture_firebase_test.dart`. The streams revision is in
  `lib/exercises/stream_examples.dart`. Each task is similar to one part
  of an example, but not the same. Read the example, close it, then
  write your code.
- **Interface and tests, not code.** The `TODO(lab)` comments say *what*
  must be true, not *how*. The tests are the specification.
- **JavaScript.** The rules tests are written in JavaScript. You read
  them; you write only the three short tests of Tasks 5a and 5b, each
  in the same shape as a test that is already in the file.
- **Exit task.** The lab ends with a short task on paper, with your laptop
  closed.
- **Stuck?** Read "If you are stuck" near the end of this file before you
  open anything else.

## Setup

You need Node.js, a Java runtime (JDK 21 or newer) and the Firebase
command-line tools. You installed them with the "Before the next lab"
checklist at the end of the week 9 lab
([`weeks/week09-networking/lab/README.md`](../../week09-networking/lab/README.md)).
If you did not, do that checklist first, or ask the TA for the copy on
the USB drive. Check: `node --version`, `java -version`,
`firebase --version`.

You can do the whole lab against the **emulators** (no project, and no
internet once the emulator files are downloaded). Every `cd` below starts from the root of the course
repository.

First, once, copy the starter into your lab repository:

```bash
dart tool/start_lab.dart 10 ../mad-labs-UGR-XXXX-YY
```

**Option A — emulators (recommended for the lab).** Use three terminals.

```bash
# Terminal 1 — the REST backend for the events feed (port 8080)
cd backend
dart run bin/server.dart
```

```bash
# Terminal 2 — the Firebase emulators, using YOUR rules (Firestore on 8081, UI on :4000)
cd ../mad-labs-UGR-XXXX-YY/week10/firebase
npm install                     # once: the rules-test packages
firebase emulators:start --only auth,firestore,storage
```

```bash
# Terminal 3 — the app
cd ../mad-labs-UGR-XXXX-YY/week10
flutter pub get                 # or: flutter pub get --offline
flutter analyze --fatal-infos   # clean before you start
flutter test                    # some tests fail until the lab is done
flutter run --dart-define=USE_FIREBASE_EMULATOR=true
```

On a **physical phone** on the same Wi-Fi as your computer, use your
computer's address (find it with `ip addr` on Linux, `ipconfig` on
Windows, or `ipconfig getifaddr en0` on macOS) in Terminal 3:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATOR=true \
  --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.20 \
  --dart-define=API_URL=http://192.168.1.20:8080
```

The generated `*.g.dart` files are already in the starter. Run
`dart run build_runner build -d` only if you change a file that has a
`part '*.g.dart'` line.

**Option B — your own project.** Follow
[`weeks/week10-firebase/firebase/README.md`](../firebase/README.md):
create the project, enable Email/Password authentication, create a
Firestore database in production mode, then run `flutterfire configure`
and move the generated `firebase_options.dart` into `lib/core/firebase/`.
Authentication and Firestore are available on the Spark plan at no
cost. Cloud Storage on a real project now needs the Blaze
(pay-as-you-go) plan and a payment card, so for photos (week 11) the
emulator is the required path.

Already in the starter: the `AuthRepository` interface and its Firebase
class (except the error mapping), the `LostFoundRepository` interface
with `_toDomain`, `_toMap` and `_guard`, the providers, the board and
the post form, the sign-in screen, and the tests for every task except
the rules tests you write.

Copy the prediction tables of this lab into one file, `predictions.md`.

## Tasks

### Task 1 — Configure and explore

**AI-use level:** 1 — Explain only. You may ask what a message or a
term means; you run the steps, write the notes and make the step 5
decision yourself.

1. **(Minimum)** Start the emulators (or configure your project) and run
   the app.
2. **(Minimum)** Open *Profile* and tap **Sign in**. Create an account.
3. **(Minimum)** Open the Emulator UI at http://localhost:4000 (or the
   Firebase console) and find your user under *Authentication*.
4. **(Minimum)** Fill in the prediction column, then sign out and open
   *Lost & found*.

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| Signed out, you open *Lost & found*. Which screen do you see, and what does it say? | | | |
| Which part of the system decided what you saw: the app, or the rules on the emulator? | | | |

You change this behaviour in Task 4.

5. **REST or Firebase in your project (Minimum).** Your group project
   needs both a REST source and Firebase (see `project/README.md`). In
   `DECISIONS.md`, write one paragraph: which data of *your* project
   comes from the REST service and which from Firebase, and why. Give
   at least two reasons from the comparison table in the notes (§1),
   for example who controls access, live updates, offline use, the
   queries you need, or cost. Name one piece of data that could go to
   either, and say what would make you move it.

### Task 2 — Map authentication errors

**AI-use level:** 2 — Review.

Firebase Auth reports a problem as a `FirebaseAuthException` with a
`code`. In `lib/features/auth/data/auth_repository.dart`, `_guard` must
turn each code into an `AppException`. This table is the requirement:

| `code` | Becomes |
|---|---|
| `invalid-email`, `email-already-in-use`, `weak-password`, `user-disabled` | `ValidationException` with a sentence that tells the user what to do |
| `invalid-credential`, `wrong-password`, `user-not-found` | `ValidationException('Wrong email or password')` — the same message for all three |
| `too-many-requests` | `ServerException` with status 429 |
| `network-request-failed` | `NetworkException` |
| anything else | `ServerException` with status 0 and Firebase's message |

The worked example is `GroupFailure.fromFirebase`, which maps other
codes to another failure type. Be ready to explain at Checkpoint A why
a wrong password and an unknown account give the same message.

```bash
flutter test test/features/auth
```

### Task 3 — The Firestore repository

**AI-use level:** 2 — Review.

**3a (Minimum).** Implement `watchItems`, `add`, `updateStatus` and
`delete` in `lib/features/lost_found/data/lost_found_repository.dart`.
The requirement in words:

- `watchItems` emits the posts of the `lost_found` collection, newest
  first (by `createdAt`), again on every change, as `LostItem` values;
- `add` stores a new post and lets Firestore choose its id;
- `updateStatus` changes the `status` field of one post and nothing else;
- `delete` removes one post;
- every write runs inside `_guard`, so a failure reaches the caller as an
  `AppException`.

Read `test/features/lost_found/lost_found_repository_test.dart` first: it
is the contract. The worked example is `StudyGroupsRepository`.

```bash
flutter test test/features/lost_found/lost_found_repository_test.dart
```

**3b — Live updates (Minimum).** Run the app with the emulators, sign in
and post an item. Fill in the prediction column first.

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| In the Emulator UI (*Firestore*), change the item's `status` to `found`. What does the app show, and do you have to touch it? | | | |
| In the Emulator UI, add a document to `lost_found` with all the fields of your post and a `createdAt` timestamp from last year. Where does it appear in the list, and why there? | | | |
| Add a document in the Emulator UI with `status` set to `maybe`. What does the board show? Which line of the repository decides that? | | | |

Delete the `maybe` document afterwards.

**3c — Offline, then online again (Minimum).** "Offline" here means that
the phone cannot reach the Firestore server, which in this lab is the
emulator on your computer. It does not mean that your computer has no
internet: the emulators do not need the internet at all. Firestore keeps
a copy of the data on the phone, and writes to that copy first.

Fill in the prediction column for every row before you start. Then turn
on aeroplane mode on the device (in the Android emulator: swipe down
from the top and tap *Airplane mode*; on a phone you may turn off Wi-Fi
instead), post an item called *Black umbrella*, and follow the rows in
order.

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| You tap *Save*. Does the form close? What does the *Save* button show? | | | |
| Tap the back arrow. Is *Black umbrella* on the board? | | | |
| In the Emulator UI on your computer, is *Black umbrella* in the `lost_found` collection? | | | |
| Turn aeroplane mode off and wait. What changes in the Emulator UI, and what changes in the app? | | | |

Then write two sentences in `predictions.md`: when does
`await _items.add(...)` finish, and why does the board show the post
before the server has it? Read the code of `_save` in
`new_lost_item_screen.dart`: what would go wrong without its `mounted`
check if you leave the form while the write is waiting?

**Checkpoint A (TA, Minimum: Tasks 1–3):**

1. Show `flutter test test/features/auth test/features/lost_found/lost_found_repository_test.dart`
   passing, and explain why two different codes give the same message.
2. Show the live update from Task 3b in both directions (app to Emulator
   UI, Emulator UI to app). Explain what `snapshots()` returns and why
   the repository converts `Timestamp` to `DateTime`.
3. Show your Task 3c table and explain what "offline" means in it.
4. Read your Task 1 step 5 paragraph aloud. The TA may ask: *the
   lecturer wants the events feed to update live on every phone; does
   that change your choice?*
5. The TA reads one row of your `predictions.md` where your prediction
   was wrong, and asks what you understand now.

### Task 4 — Redirect on the authentication state

**AI-use level:** 2 — Review.

In `lib/core/router/router.dart`, the router provider already rebuilds
the router whenever the user signs in or out. Write the `redirect`
function (see the `TODO(lab)` comment). It must give these four
behaviours:

1. **(Minimum)** signed out, opening any lost-and-found page shows the
   sign-in screen;
2. **(Minimum)** after signing in, you land on the board (not on the
   events feed);
3. opening `/lost-found/new` while signed out and then signing in takes
   you to the **form**, not the board;
4. **(Minimum)** signing out while on the board shows the sign-in screen.

```bash
flutter test test/features/lost_found/lost_found_flow_test.dart
```

Then check the four behaviours in the app.

### Task 5 — Security rules

**AI-use level:** 2 — Review for steps 5c and 5d. Steps 5a and 5b are
level 1 — Explain only: decide each row and write each test yourself;
you may ask an assistant only to explain a term or an error message.

All commands in this task run in
`week10/firebase` of your lab repository. If the emulators are
running in Terminal 2, stop them first (Ctrl+C): `emulators:exec`
starts its own Firestore emulator on the same port.

```bash
cd ../mad-labs-UGR-XXXX-YY/week10/firebase
firebase emulators:exec --only firestore "npm test"            # tests YOUR firestore.rules
firebase emulators:exec --only firestore "npm run test:weak"   # the same tests against weak.rules
```

The output names the rules file at the start of every test name, so you
can always see which file was tested.

**5a — Evaluate a set of rules (Minimum).** A classmate wrote
`firebase/weak.rules`. Sara owns the post `lost_found/a` (title *Blue
backpack*, status `lost`). For each request, write *allowed* or
*denied*, and the line of `weak.rules` that decides it. Then write
whether it *should* be allowed, using the requirement in step 5c.

| # | Request | Allowed or denied? | Deciding line | Should it be allowed? |
|---|---|---|---|---|
| 1 | A signed-out user reads `lost_found/a` | | | |
| 2 | Abel reads `lost_found/a` | | | |
| 3 | Sara creates `lost_found/b` in her own name, with a title of 300 characters | | | |
| 4 | Sara creates `lost_found/b` with `authorUid` set to Abel's uid | | | |
| 5 | Abel sets the status of `lost_found/a` to `returned` | | | |
| 6 | Sara sets the title of `lost_found/a` to `''` (empty) | | | |
| 7 | Sara sets the `authorUid` of `lost_found/a` to Abel's uid | | | |
| 8 | Abel deletes `lost_found/a` | | | |
| 9 | Abel creates `lost_found/c` in his own name with only `title: 'Keys'` and `status: 'found'` | | | |
| 10 | Sara writes the document `secrets/s` | | | |

Before you run anything, add one more prediction:

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| Which of the tests already in `test/rules.test.js` fail with `npm run test:weak`? | | | |

Run `npm run test:weak` and fill in the last columns. Then choose
**two** requests from your table that `weak.rules` allows but should
deny. For each one, write a rules test in the first `TODO(lab)` slot of
`test/rules.test.js`, in the same shape as the tests above it. Run
`npm run test:weak` again: your two tests must **fail**. A test that
passes against `weak.rules` does not find its weakness.

**5b — Red: a test before the rules (Minimum).** The requirement says an
update must keep the author unchanged. In the second `TODO(lab)` slot,
write the test *the author cannot hand a post to someone else*: Sara's
post is stored (use `saraHasAPost()`), then Sara sends an update that
sets `authorUid` to `'abel'`, and the request must fail. Write it
**before** you change `firestore.rules`.

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| Run `npm test` now. Does your test fail? What is the message, and why? | | | |

Keep the failing output on screen or take a screenshot: you show it at
Checkpoint B.

**5c — Green: write the rules (Minimum).** `firestore.rules` in the
starter lets any signed-in user do anything. Replace the rules for
`lost_found` so that:

- reading requires a signed-in user;
- creating requires that `authorUid` equals the signer's uid and that
  the document is well formed: `title` a string of 1–120 characters,
  `description` a string of at most 2000 characters, `status` one of
  `lost`, `found`, `returned`, `authorUid` and `authorName` strings, and
  `createdAt` a timestamp;
- updating requires the stored author, keeps the author unchanged, and
  checks again that the document is well formed;
- deleting requires the stored author;
- every other collection stays closed.

Run `npm test` until every test passes, including your three. Then run
`npm run test:weak` once more: your Task 5a tests still fail there,
because `weak.rules` did not change.

**5d — When a rule denies a request (Minimum).** Start the emulators again
in Terminal 2 (they now use your rules) and run the app. Change `post()`
in `lost_found_repository.dart` for a moment so that it sends
`authorUid: 'someone-else'` instead of `user.uid`. Fill in the
prediction column, then hot restart and post an item.

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| What does the user see? | | | |
| Which `code` does Firestore report, and which line of `_guard` turns it into that message? | | | |

Then follow "When a rule denies a request" in the week 10 notes (§5)
step by step, and write in `predictions.md`: what the *Requests* tab of
the Emulator UI shows for the request (the path, the method, and the
rule line it marks), the rules test that repeats the same request, and
one sentence that says whether the fault is in the rules or in the data
the app sent. Undo the change to `post()`.

### Task 6 — Your own design: comments on a post

**AI-use level:** 2 — Review. Make the decisions yourself first; then
you may ask an assistant to criticise them.

Users want to comment on a lost-and-found post ("I saw it near the
library"). The requirement: anyone signed in can read the comments of a
post, newest last; a signed-in user can add a comment in their own name;
the author of a comment can delete it. Write in `DESIGN.md` (Minimum):

1. the Firestore path of a comment, and why you chose it;
2. the fields of a comment document, with their types;
3. the query (or queries) the comments screen needs, and whether it
   needs an index you must create;
4. the rules for comments, written in words or as rules: who may read,
   create and delete, and what a new comment must contain;
5. one denormalisation choice (a value you copy into the comment), and
   what happens to it when the original value changes.

You do not implement it. You defend one decision at Checkpoint B.

<details><summary>Step-by-step help</summary>

1. Compare two places for comments: a sub-collection under each post
   (`lost_found/{itemId}/comments/{commentId}`) or one top-level
   `comments` collection with an `itemId` field. For each, write the
   query that loads the comments of one post.
2. List what the screen shows for each comment (the text, who wrote it,
   when). Decide which of these must be stored in the comment so that
   the list needs no second read.
3. Look at the read rule for `lost_found` (notes §5) and the
   requirement for creating a post in Task 5c. Which parts carry over to
   comments, and which are new (for example a maximum length)?
4. Decide what should happen to the comments when a post is deleted.
   Does Firestore delete a sub-collection when its parent document is
   deleted?

</details>

**Checkpoint B (TA, Minimum: Tasks 4–6):**

1. Show the four redirect behaviours in the app.
2. Show your Task 5a table, then your two tests failing with
   `npm run test:weak`.
3. Show your failing output from Task 5b, then `npm test` passing.
4. Show your Task 5d record, and explain the difference between
   `resource.data` and `request.resource.data`, and why validation is
   repeated in the rules when the form already validates.
5. **Defend your decision** from Task 6. The TA may ask: *a post is
   deleted; what happens to its comments in your design?*
6. The TA reads your AI note.

### Task 7 — Extra task

**AI-use level:** 3 — Draft and verify.

Either: add **Sign in with Google** (`google_sign_in`; enable the
provider in the console; it needs a real project, not the emulator, for
a full round trip).

Or: add a **My posts** filter to the board with a Firestore query
(`where('authorUid', isEqualTo: uid)`), and explain what happens to the
rules and to the required index when you also sort by `createdAt`.

## If you are stuck

Try each level in order, and stop as soon as you can continue.

**Task 2 — the error mapping**
1. *Question:* which part of the exception says what went wrong?
   (Hover over `FirebaseAuthException` in your editor.)
2. *Steps:* (1) a `switch` expression on `e.code`; (2) one case per row
   of the table, with `||` for codes that share a result; (3) `_` for
   anything else; (4) `throw` the result.
3. *Completion:* fill in the two blanks.
   ```dart
   throw switch (e.code) {
     'invalid-credential' || 'wrong-password' || 'user-not-found' =>
       const ValidationException('Wrong email or password'),
     'network-request-failed' => ________________,
     // ... the other rows of the table ...
     _ => ________________,
   };
   ```

**Task 3 — watchItems**
1. *Question:* which method of a query gives a `Stream`, and what does
   each event of that stream contain?
2. *Steps:* (1) start from `_items`; (2) sort by `createdAt`, newest
   first; (3) `snapshots()`; (4) `map` each snapshot to a list, with
   `_toDomain` for each document.
3. *Completion:* fill in the two blanks.
   ```dart
   return _items
       .________________
       .snapshots()
       .map((snapshot) => ________________);
   ```

**Task 4 — the redirect**
1. *Question:* the redirect runs before every navigation. Which two
   facts does it need to decide? (Look at its parameters and at
   `signedIn`.)
2. *Steps:* (1) read the location the user asked for; (2) if signed out
   and the location starts with `Routes.lostFound`, go to sign-in and
   keep the location in a query parameter `from`; (3) if signed in and
   on sign-in, go to `from`, or to the board; (4) otherwise `null`.
3. *Completion:* fill in the two blanks.
   ```dart
   final location = state.matchedLocation;
   if (!signedIn && location.startsWith(Routes.lostFound)) {
     return ________________;
   }
   if (signedIn && location == Routes.signIn) {
     return ________________;
   }
   return null;
   ```

**Task 5b — the test written first**
1. *Question:* which test in the file already stores Sara's post first
   and then sends an update as another user?
2. *Steps:* (1) `await saraHasAPost()`; (2) a Firestore instance for
   Sara with `authenticatedContext`; (3) `updateDoc` with the new
   `authorUid`; (4) wrap it in `assertFails`.
3. *Completion:* fill in the two blanks.
   ```js
   test('the author cannot hand a post to someone else', async () => {
     await saraHasAPost();
     const sara = testEnv.authenticatedContext('sara').firestore();
     await ________________(updateDoc(doc(sara, 'lost_found/a'), ________________));
   });
   ```

**Task 5c — the rules**
1. *Question:* in an update, which variable holds the post as it is
   stored, and which holds the post as it will be after the write?
2. *Steps:* (1) a function `signedIn()` (notes §5); (2) a function that
   checks the incoming document is well formed, with
   `let data = request.resource.data;`; (3) one `allow` line each for
   read, create, update and delete; (4) run `npm test` after each line,
   and read which test turns green.
3. *Look at:* `weak.rules` and your Task 5a table: each "should be
   denied" row tells you a check that is missing there.

## Exit task

At the end of the lab, close your laptop. The TA gives you one short
question on paper. It is like the tasks in this lab but not the same. You
have until the TA collects the papers. It is worth 2 of the 10 points and
shows you, and the instructor, what you can do without help.

## Rubric (10 points)

The TA records a level for each checkpoint and writes one "Next step"
line for you.

| What is checked | Not yet | Working | Can explain and change it |
|---|---|---|---|
| **Checkpoint A** — account created; REST-or-Firebase paragraph for your project explained; authentication errors mapped; repository complete; live updates both ways; offline table explained | 0 | 2 | 3 |
| **Test written first and seen failing (show the TA)** — the Task 5b rules test | 0 | 1 | 2 |
| **Checkpoint B** — redirect; weak-rules table and two tests that fail against `weak.rules`; your rules pass all tests; Task 5d record; design defended; AI note | 0 | 2 | 3 |
| **Exit task** (marked 0–2 by the TA from the key) | | | |

*Next step (written by the TA):* ______________________________

## AI note

Add a file `AI_NOTE.md` with three lines. The TA reads it at
Checkpoint B.

1. Which task did you use an assistant for (or "none")?
2. What did it get wrong, or what did you not understand?
3. What did you check yourself, and how?

## Submit

Lab work is individual. Push your lab work (with
`firebase/firestore.rules` and your tests in
`firebase/test/rules.test.js`), `predictions.md`, `DECISIONS.md`,
`DESIGN.md` and `AI_NOTE.md` to `week10/` of your lab repository by the
start of the next lab. Do **not** commit `firebase_options.dart` or
`google-services.json` for a project that is not yours, and do not
commit `node_modules/`.

Make at least one commit for each required task, with the week and the
task in the message, for example `feat(week10): task 2 <what changed>`,
and push. Before the deadline, run `dart tool/check_lab_commits.dart
../mad-labs-UGR-XXXX-YY 10` from the root of the course repository. Your
work is collected from GitHub at the start of the next lab. A required
task without a commit costs 1 of the 10 rubric points (see
`guides/lab-repository.md`).

**Milestone 2** (the `m2` tag) is due at the end of week 10 and requires
both remote data sources working: REST and Firebase.
