# Week 14 — Release: flavours, signing, stores, accessibility, localisation

**Outline:** the course description ends with "app distribution". This
week covers it, together with the two things a store and its users
expect: accessibility and a second language.
**Slides:** https://betsegawlemma.github.io/mobile-application-development-course/week14/
**Lab:** [lab/README.md](lab/README.md) · **Quiz:** [quiz.md](quiz.md)

## Learning outcomes

By the end of this week you can:

1. **Configure** build flavours so one code base produces development,
   staging and production builds that can coexist on one phone.
2. **Sign** an Android release build and **explain** why the keystore
   must be backed up and never committed.
3. **Prepare** a release: identity, version, icon, listing, a way to
   reach users with or without a store account, and a privacy policy
   and data-safety table that **match** what the code does.
4. **Localise** an app with `flutter_localizations` and ARB files,
   including plurals, placeholders and a locale fallback, and **judge** a
   machine translation against your own.
5. **Audit** an app with a screen reader and a large system font, rate
   each problem by severity, and **test** the checks that can be
   automated.

## Before the lecture

- Read *Build and release an Android app*:
  https://docs.flutter.dev/deployment/android
- Read *Internationalizing Flutter apps*:
  https://docs.flutter.dev/ui/internationalization

---

## 1. Flavours

### Why this matters
A tester's build must point at a test server, and it must be installable
next to the real app. Rebuilding manually and remembering to change a
URL is how a development endpoint reaches production.

```dart
// weeks/week14-release/lab/solution/lib/core/app_config.dart
enum Flavour {
  development('Campus Companion (dev)', '.dev'),
  staging('Campus Companion (staging)', '.staging'),
  production('Campus Companion', '');
```

The Dart side reads a compile-time constant:

```dart
// weeks/week14-release/lab/solution/lib/core/app_config.dart
static const _flavourName = String.fromEnvironment(
  'FLAVOUR',
  defaultValue: 'development',
);
```

The Android side declares the flavours so each gets its own application
id and name:

```kotlin
// weeks/week14-release/lab/solution/android/app/build.gradle.kts.flavours.example
productFlavors {
    create("development") {
        dimension = "environment"
        applicationIdSuffix = ".dev"
        resValue("string", "app_name", "Campus Companion (dev)")
    }
    // ...
}
```

```bash
flutter run --flavor development --dart-define=FLAVOUR=development
flutter build appbundle --flavor production --dart-define=FLAVOUR=production \
  --dart-define=API_URL=https://api.example.et
```

A `Banner` on every non-production build means a screenshot from a
tester always says which build it came from.

---

## 2. Signing

Android requires every release to be signed, and **the same key** must
sign every update. The key lives in a keystore file:

```bash
keytool -genkey -v -keystore ~/campus-companion.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias campus
```

Gradle reads its location and passwords from an uncommitted file:

```properties
# weeks/week14-release/lab/solution/android/key.properties.example
storePassword=
keyPassword=
keyAlias=campus
storeFile=/absolute/path/to/campus-companion.jks
```

```gitignore
android/key.properties
**/*.jks
**/*.keystore
```

Two rules, with no exceptions:

- **Never commit the keystore or its passwords.** Whoever has them can
  publish an update to your app.
- **Back the keystore up in two safe places.** A lost keystore means the
  app can never be updated again — a new application id and a new
  listing, with no way to move the existing users.

(Play App Signing lets Google hold the final key, which removes the
second risk; you still need an upload key.)

Obfuscation is worth turning on, with the symbols kept so crash reports
can be read:

```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

iOS signs through Xcode with a distribution certificate and a
provisioning profile from the Apple Developer programme, which costs
99 USD a year — this course does not require it.

---

## 3. Getting the app to its users

### Through Google Play
Play expects an **app bundle** (`.aab`), not an APK; Google builds the
per-device APKs. Upload to an **internal testing** track first and
install from the store link: a build that works over `flutter run` can
still fail when signed and delivered by the store.

Two conditions come before any of that. At the time of writing (check
the Play Console help for the current rules):

- a Google Play developer account costs **a one-time registration fee**,
  paid online by card;
- a **new personal developer account** must run a **closed test with at
  least 12 testers for 14 days** before it can publish to production.
  Twelve classmates who keep the app installed for two weeks is a plan
  you make early, not in the last week.

This course does not require a store account. Your project's release is
a signed build attached to the `final` tag.

### Without a store: sharing the APK
A signed APK can be sent directly (a link, a USB cable, a messaging
app), and the user installs it after allowing the app that opens it to
"install unknown apps" (Android Settings → Apps → Special app access).
This is called *sideloading*. It costs nothing and needs no account,
but:

- the user must turn off a protection to install it, and many people
  should not be asked to do that;
- nobody checks the APK on the way: anyone can rebuild your app with
  harmful code and share it under the same name. Publish the APK's
  SHA-256 checksum (`sha256sum app-production-release.apk`) where users
  can compare it;
- there are no automatic updates: you must tell users about each new
  version, and Android installs it as an update only if it is signed
  with the **same key** (section 2);
- there are no crash reports or reviews unless you add them.

### The listing
What the store listing asks for, and what usually delays people:

- a **privacy policy URL** — required as soon as the app collects
  anything, and an email address counts;
- the **data safety** form (below);
- screenshots **from the release build, in every supported language**;
- a content rating questionnaire and a target-audience declaration.

Roll out in stages (10 %, 50 %, everyone) and watch the crash-free rate
before widening. Connect crash reporting **before** the first public
release, not after the first complaint.

### Privacy policy and data safety
Both answer the same questions, for a user and for the store: what the
app collects, why, where it is stored, who can see it, and how to
delete it. "Collected" means the data **leaves the phone**: notes in a
local database are not collected; a post written to Firestore is. The
answers must match the code, so write them **from the code**: the
permissions in `AndroidManifest.xml`, the map each repository writes,
the body of each request, each file uploaded. This is the same decision
as the consent dialog in week 13: what leaves the device, and who
receives it.

An example for a different app, a library seat-booking app that stores
bookings in Firestore:

| Data | Collected? | Why | Shared with a third party? | Optional? | Encrypted in transit? | Can the user delete it? | Where in the code |
|---|---|---|---|---|---|---|---|
| Student id | Yes | Only the student can cancel their booking | No (Firebase stores it for us) | Required to book | Yes | Yes, with the account | `BookingRepository.add` (`studentId`) |
| Seat and time | Yes | The booking itself | No | Required to book | Yes | Yes, cancel in the app | `BookingRepository.add` (`seat`, `start`) |
| Favourite seats | No — stays in `shared_preferences` | — | — | — | — | — | `FavouritesRepository` |

Read the Play Console help on the data safety form for the exact
categories and for what counts as "sharing" before you fill in the real
form. The full release list is in
[`RELEASE.md`](lab/solution/RELEASE.md); the lab asks you to write your
own for your project.

---

## 4. Localisation

### Why this matters
An app used in Ethiopia that exists only in English excludes most of the
people it is for. Adding translations to a finished app means finding
every string in every screen; putting them in ARB files from the start
costs little.

### ARB files
Strings live in `lib/l10n/app_<locale>.arb`. The template file carries a
description for every message, because a translator sees the string
without its context:

```json
// weeks/week14-release/lab/solution/lib/l10n/app_en.arb
"notesDeleted": "Deleted \"{title}\"",
"@notesDeleted": {
  "description": "Snackbar after a note is swiped away.",
  "placeholders": { "title": { "type": "String" } }
},

"notesCount": "{count, plural, =0{No notes} =1{1 note} other{{count} notes}}",
"@notesCount": {
  "description": "Number of notes. Languages differ in how they count, so this is a plural message, not string concatenation.",
  "placeholders": { "count": { "type": "int" } }
}
```

**Never build a sentence by concatenation.** `'$count notes'` is wrong
in most languages; the ICU plural form above is right, and the generator
produces a method per message:

```dart
// weeks/week14-release/lab/solution/test/l10n/localisation_test.dart
final en = AppLocalizationsEn();
expect(en.notesCount(5), '5 notes');
expect(en.notesDeleted('Shopping'), 'Deleted "Shopping"');
```

In a widget, the same object comes from `AppLocalizations.of(context)`.

`flutter gen-l10n` (configured by `l10n.yaml`) writes the Dart classes;
the app installs the delegates:

```dart
// weeks/week14-release/lab/solution/lib/app.dart
localizationsDelegates: AppLocalizations.localizationsDelegates,
supportedLocales: AppLocalizations.supportedLocales,
locale: languageCode == null ? null : Locale(languageCode),
```

`locale: null` follows the device. The in-app language setting is stored
in `shared_preferences` like the theme.

### The fallback trap
When the device's language is not supported, Flutter uses
`supportedLocales.first`. The generated list is in alphabetical order,
so for Campus Companion that is Amharic (`am` comes before `en`): a phone
set to French shows Amharic. It is a bug that appears only on a device
nobody in the team owns, so it needs a test, and a function that
chooses the fallback on purpose. `MaterialApp` has two places for that
function: `localeResolutionCallback` receives the device's one locale,
and `localeListResolutionCallback` receives the user's whole list of
preferred languages. The lecture example is the second:

```dart
// weeks/week14-release/lab/solution/lib/exercises/lecture_release.dart
Locale pickPreferredLocale(
  List<Locale>? preferred,
  Iterable<Locale> supported, {
  Locale fallback = const Locale('en'),
}) {
  for (final wanted in preferred ?? const <Locale>[]) {
    final match = supported
        .where((locale) => locale.languageCode == wanted.languageCode)
        .firstOrNull;
    if (match != null) return match;
  }
  return fallback;
}
```

A user who lists French first and Amharic second gets Amharic; a user
who lists only French and Swahili gets English. It matches on the
language code only, so `am_ET` finds `am`. Its tests are in
`test/exercises/lecture_release_test.dart`. In the lab you write the
tests first, then the one-locale version for the app.

### Checking a translation
A machine translation is a draft, like an assistant's code. Amharic is a
language where machine output is often weak, and you are the expert.
Check each message for:

1. **Meaning** — read the `description`: "Free" on an event badge means
   "costs nothing", not "empty".
2. **Natural wording** — what a speaker would write on a phone screen,
   with the same words and the same form of address as the rest of the
   app.
3. **Placeholders** — `{title}` must stay `{title}`. A translated name
   stops `flutter gen-l10n`; a dropped placeholder compiles, and the user
   never sees the title. Only a test or a careful reader finds the
   second.
4. **Plural forms** — `other` is required, and the number must still
   appear where the English has it.
5. **Length** — Amharic text is longer than English in places; check
   the screen.

### Beyond strings
`DateFormat` and `NumberFormat` from `intl` already follow the locale
(week 8). Right-to-left languages need `Directionality`, which Flutter
handles when you use `EdgeInsetsDirectional` and `start`/`end` instead
of `left`/`right`. Check every language for text that is cut off.

---

## 5. Accessibility

Roughly one in six people has a disability, and many more use a large
font because their eyes are tired. Material widgets already provide most
of what is needed; the rest is mostly labels.

### Semantics
A screen reader reads the *semantics tree*, which Flutter builds next to
the widget tree. A card of four widgets is read as four separate items
unless you make it one node. The lecture example is a study-room card:

```dart
// weeks/week14-release/lab/solution/lib/exercises/lecture_release.dart
return Semantics(
  container: true,
  button: onTap != null,
  label: semanticLabel,
  // The label replaces the children, so the four parts are not read
  // again. That also removes the tap of the InkWell below, so the
  // node needs its own onTap.
  excludeSemantics: true,
  onTap: onTap,
  child: Card(
```

Without `excludeSemantics`, the screen reader reads the label and then
the parts again. Without `onTap`, the user hears "button" but cannot
activate it. The test in `test/exercises/lecture_release_test.dart`
checks all three. In an app, the label is a **localised** message with
placeholders: a screen reader in Amharic should not read English.

Other essentials:

- every `IconButton` has a `tooltip` (which is also its semantic label);
- every image that carries meaning has a `semanticLabel`; decoration has
  `excludeFromSemantics: true`;
- tap targets are at least 48 dp;
- colour is never the only signal — the lost-and-found board shows a
  letter as well as a colour.

### Testing it
```dart
// weeks/week14-release/lab/solution/test/accessibility_test.dart
final handle = tester.ensureSemantics();

await expectLater(tester, meetsGuideline(textContrastGuideline));
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

handle.dispose();
```

Four lines catch contrast, tap-target size and unlabelled controls. The
large-font case is the golden test from week 12 and a layout test with
`TextScaler.linear(2)` here. They cannot know whether a label is in the
wrong language, whether the reading order makes sense, or whether
information is missing from a label.

### Auditing with a screen reader
So the tests are not the end: go through each screen with TalkBack
(Android: Settings → Accessibility → TalkBack; swipe right for the next
item, double-tap to activate) and then with the largest font. Do the
task a user does on that screen, and check six points: **labels**,
**focus order**, **contrast**, **touch targets**, **text scale 200 %**,
and **colour as the only signal**. For each problem, write who is
affected and how severe it is:

- **blocks use** — the user cannot finish the task;
- **makes use harder** — the user can finish, with effort or a guess;
- **minor** — the user notices, but it does not slow them down.

Fix the most severe first. Without an Android device, the guideline tests
and a large-font test are the part of the audit you can still do; say
which checks they leave out.

---

## Common mistakes

1. **Committing the keystore or `key.properties`.**
2. **No backup of the keystore** — the app can never be updated again.
3. **Shipping a debug build** to the store, or a production build
   pointing at a development server.
4. **An application id that has to change later** — it cannot.
5. **A build number that does not increase** — the store rejects it.
6. **Concatenating translated strings** instead of using placeholders
   and plurals.
7. **`supportedLocales.first` as the accidental fallback.**
8. **Translating the interface but not the semantic labels.**
9. **`IconButton` without a `tooltip`** — unnamed for a screen reader.
10. **Colour as the only signal.**
11. **Filling the data safety form from memory** instead of from the
    code — it is checked against what the app actually does.
12. **Keeping a machine translation without reading it** — a dropped
    placeholder compiles and a wrong meaning passes every tool.
13. **A semantic label without `excludeSemantics`**, so the parts are read
    a second time, or with it but without `onTap`, so the button cannot
    be activated.

## Industry note

Release is the step where real users first use the project, and most of
the checklist exists because someone once skipped it. The keystore rule
in particular has no exceptions: teams have lost every existing user of
an app because one laptop was reformatted. Accessibility and
localisation are more and more often in contracts — public-sector work
in many countries requires the first, and any app aimed at Ethiopia
needs the second. Both cost much less when they are done from the
start, which is why they are in this course and not left until the
end.

## Preparing for the final exam

The final exam covers weeks 1–14 and includes design questions (Part F):
you choose between options and justify the choice, for example how to
release an app without a store account. `../../syllabus/exams.md` has
the blueprint, the one-page API reference sheet and sample questions.
Practise them on paper, without an assistant.

## Further reading

- Build and release for Android: https://docs.flutter.dev/deployment/android ·
  iOS: https://docs.flutter.dev/deployment/ios
- Flavours: https://docs.flutter.dev/deployment/flavors
- Internationalisation: https://docs.flutter.dev/ui/internationalization
- Accessibility: https://docs.flutter.dev/ui/accessibility
- Play Console data safety: https://support.google.com/googleplay/android-developer/answer/10787469
- Play Console help (registration and testing requirements for new
  personal accounts): https://support.google.com/googleplay/android-developer/
- Obfuscation and symbols: https://docs.flutter.dev/deployment/obfuscate

## Key terms

All key terms of the course, in one list: [`guides/glossary.md`](../../guides/glossary.md).

- **flavour** — one variant of the app built from the same code, with
  its own application id, name and settings (development, staging,
  production).
- **keystore** — the file that holds the private key that signs every
  release; the same key must sign every update.
- **app bundle (`.aab`)** — the file a store expects; the store builds
  the APK for each device from it.
- **sideloading** — installing an APK directly, not from a store, after
  allowing "install unknown apps".
- **closed test** — a store release to a fixed list of testers before
  the app is public.
- **privacy policy** — a text for users that says what the app collects,
  why, where it is stored, and how to delete it.
- **data-safety form** — the store's questions about the same things;
  the answers must match the code.
- **collected (data)** — data that leaves the phone.
- **ARB file** — a JSON file with the app's messages in one language,
  plus a description of each.
- **placeholder** — a named gap in a message, such as `{title}`, filled
  in by the code.
- **ICU plural** — a message with one form for each number case
  (`=0`, `=1`, `other`), so each language can count in its own way.
- **locale fallback** — the language the app uses when the device's
  language is not supported.
- **semantics tree** — the description of the screen that Flutter gives
  a screen reader: labels, roles and actions.
- **screen reader** — software that reads the screen aloud and lets the
  user act on it with gestures; on Android, TalkBack.
- **tap target** — the area that reacts to a tap; at least 48 × 48 dp.
- **text scale** — the user's font-size setting, which multiplies every
  text size in the app.
- **severity** — how much a problem stops a user: blocks use, makes use
  harder, or minor.
