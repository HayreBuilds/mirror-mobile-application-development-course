# Firebase configuration for Campus Companion

## Create your own project

1. https://console.firebase.google.com → **Add project**. Disable Google
   Analytics; it is not needed.
2. **Build → Authentication → Get started → Email/Password → Enable.**
3. **Build → Firestore Database → Create database → Production mode**,
   region `eur3` or `nam5`.
4. *Optional.* **Build → Storage → Get started** (photos, week 11). This
   step needs the Blaze (pay-as-you-go) plan and a payment card. Without
   it, use the Storage emulator for photos, which the labs do anyway.
5. In the app folder:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<your-project-id>
   ```
   This writes `lib/firebase_options.dart` and the platform files. Move
   the generated file over `lib/core/firebase/firebase_options.dart`, or
   change the import.

Authentication and Firestore fit inside the free Spark plan, with no
payment details. Cloud Storage on a real project needs the Blaze plan, so
the course treats the Storage **emulator** as the required path for photos.
Check https://firebase.google.com/pricing before the term, as plans change.

## Deploy the rules

```bash
npm install -g firebase-tools
firebase login
firebase deploy --only firestore:rules,storage --project <your-project-id>
```

Never leave a database in "test mode": those rules allow anyone on the
internet to read and write everything for 30 days.

## Run the emulators (offline development)

You need Node.js (LTS) and a Java runtime (JDK 21 or newer). The first
start downloads the emulator files, so do it once while you have
internet.

```bash
# from the repository root
cd weeks/week10-firebase/firebase
firebase emulators:start --only auth,firestore,storage    # UI on :4000
```

Then run the app against them, from the app folder:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATOR=true
```

| Emulator | Port |
|---|---|
| Authentication | 9099 |
| Firestore | 8081 (the course REST backend uses 8080) |
| Storage | 9199 |
| Emulator UI | 4000 |

`firebase.json` sets `"host": "0.0.0.0"`, so a physical phone on the same
Wi-Fi can reach the emulators. Add your computer's address to the run
command: `--dart-define=FIREBASE_EMULATOR_HOST=192.168.1.20`.

The emulators keep no data between runs unless you pass
`--import`/`--export-on-exit`. They need no internet and no project
billing, so they are the fallback when the network is slow.

## Test the security rules

```bash
# from the repository root
cd weeks/week10-firebase/firebase
npm install
firebase emulators:exec --only firestore "npm test"
```

These are the reference rules. In lab 10 you test your own rules from
`weeks/week10-firebase/lab/starter/firebase/`, which has its own copy of
the tests.

`test/rules.test.js` checks that a signed-out user cannot read the board,
that a user cannot post in someone else's name, that malformed posts are
rejected, and that only the author can edit or delete a post.

To run the same tests against another rules file in this folder, set
`RULES_FILE`, or use the script for `weak.rules` (the rules students
judge in lab 10, Task 5a), which works on every operating system:

```bash
firebase emulators:exec --only firestore "npm run test:weak"
```

The test names start with the name of the rules file that was tested.
