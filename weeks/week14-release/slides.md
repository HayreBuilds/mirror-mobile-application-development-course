---
marp: true
theme: course
title: "Week 14 — Release"
paginate: true
footer: "Mobile Applications Development · Week 14 · Betsegaw Lemma · AAU"
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Release

Flavours · signing · reaching users · localisation · accessibility

Week 14 · Mobile Applications Development
B.Sc. Computer Science · Addis Ababa University

---

## Lecture topics

1. Flavours: one code base, several builds
2. Signing, and the keystore rule
3. Reaching users: store, APK, privacy
4. Localisation
5. Accessibility

---

<!-- _class: lead -->

# 1 · Flavours

---

## Why

A tester's build must

- point at a **test** server
- be installable **next to** the real app
- be obviously **not** the real app in a screenshot

Rebuilding manually and remembering to change a URL is how a development endpoint reaches production.

---

## In Dart and in Gradle

```dart
// lab/solution/lib/core/app_config.dart
enum Flavour {
  development('Campus Companion (dev)', '.dev'),
  staging('Campus Companion (staging)', '.staging'),
  production('Campus Companion', '');
}

static const _flavourName =
    String.fromEnvironment('FLAVOUR', defaultValue: 'development');
```

```kotlin
// lab/solution/android/app/build.gradle.kts.flavours.example
create("development") {
  dimension = "environment"
  applicationIdSuffix = ".dev"
  resValue("string", "app_name", "Campus Companion (dev)")
}
```

---

## Building each one

```bash
flutter run   --flavor development --dart-define=FLAVOUR=development

flutter build appbundle --flavor production \
  --dart-define=FLAVOUR=production \
  --dart-define=API_URL=https://api.example.et
```

A `Banner` on every non-production build ⇒ a tester's screenshot always says which build it came from.

---

<!-- _class: lead -->

# 2 · Signing

---

## Every release is signed — with the same key, forever

```bash
keytool -genkey -v -keystore ~/campus-companion.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias campus
```

```properties
# android/key.properties — NEVER committed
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

---

## Two absolute rules

> **Never commit the keystore or its passwords.**
> Whoever has them can publish an update to your app.

> **Back the keystore up in two safe places.**
> A lost keystore means the app can **never be updated again** — new
> application id, new listing, no way to move your users.

Teams have lost every existing user of an app because one laptop was reformatted.

---

## Obfuscation, with the symbols kept

```bash
flutter build appbundle --release \
  --obfuscate --split-debug-info=build/symbols
```

Without the symbols, every crash report is unreadable.
Keep them with the git tag for that release.

*iOS:* Xcode, a distribution certificate and a provisioning profile —
99 USD a year, not required for this course.

---

<!-- _class: lead -->

# 3 · Reaching users

---

## What Play expects

- an **app bundle** (`.aab`), not an APK — Google builds the per-device APKs
- an application id that is **final** — it can never change
- a build number that **increases** on every upload
- **internal testing** track first: install from the store link before anyone else sees it

A build that works over `flutter run` can still fail when signed and delivered by the store.

---

## Before Play: an account and twelve testers

At the time of writing — check the Play Console help:

- a developer account costs **a one-time registration fee**, paid by card
- a **new personal account** must run a **closed test with at least 12 testers for 14 days** before production

Plan the testers early. This course does **not** require a store account: your release is a signed build on the `final` tag.

---

## Without a store: sharing the APK

The user allows "install unknown apps", then opens the APK (*sideloading*).

| It costs nothing, but… | What you do about it |
|---|---|
| anyone can share a changed copy under your name | publish the SHA-256 checksum |
| no automatic updates | tell users; sign every update with the **same key** |
| no crash reports or reviews | add them yourself |
| users must turn off a protection | ask only people who understand the risk |

---

## What usually delays people

| Item | Note |
|---|---|
| **Privacy policy URL** | required as soon as anything is collected — an email address counts |
| **Data safety form** | what, why, shared?, deletable? — checked against what the app does |
| Screenshots | from the **release** build, in **every** language |
| Content rating | a questionnaire |
| Crash reporting | connect it **before** the first public release |

Roll out in stages: 10 % → 50 % → everyone, watching the crash-free rate.

---

## Privacy and data safety: write it from the code

**Collected** = the data **leaves the phone**.

1. every permission in `AndroidManifest.xml`
2. every key of every map a repository writes
3. every request body and every upload
4. what stays on the phone (local database, `shared_preferences`)

Same question as the consent dialog in week 13: what leaves the device, and who receives it?

---

<!-- _class: pause -->

## Is this row right?

A lost-and-found post stores `latitude` and `longitude` in Firestore when the user attaches a place.

The data-safety form says: **Location — not collected.**

---

<!-- _class: lead -->

# 4 · Localisation

---

## ARB files, with descriptions

```json
// lab/solution/lib/l10n/app_en.arb
"notesDeleted": "Deleted \"{title}\"",
"@notesDeleted": {
  "description": "Snackbar after a note is swiped away.",
  "placeholders": { "title": { "type": "String" } }
},

"notesCount": "{count, plural, =0{No notes} =1{1 note} other{{count} notes}}",
```

A translator sees the string **without** its context — the description is what makes it translatable.

---

## Never concatenate a sentence

```dart
Text('$count notes')                       // ✗ wrong in most languages

Text(AppLocalizations.of(context).notesCount(count))   // ✓ ICU plural
```

```dart
AppLocalizations.of(context).notesDeleted('Shopping')  // 'Deleted "Shopping"'
```

`flutter gen-l10n` generates a **method per message**, with typed placeholders.

---

## Installing it

```dart
// lab/solution/lib/app.dart
localizationsDelegates: AppLocalizations.localizationsDelegates,
supportedLocales: AppLocalizations.supportedLocales,
locale: languageCode == null ? null : Locale(languageCode),   // null = follow the device
```

The in-app language choice is stored in `shared_preferences`, like the theme (week 8).

---

## The fallback trap

No match for the device's language ⇒ Flutter uses `supportedLocales.first`.
The generated list is alphabetical: `am` before `en`.

**A French phone shows Amharic** — on a device nobody on the team owns. ⇒ choose the fallback on purpose, and **test** it.

| `MaterialApp` parameter | receives |
|---|---|
| `localeResolutionCallback` | the device's one locale (the lab) |
| `localeListResolutionCallback` | the user's whole list (the lecture example) |

---

## Lecture example: the user's list of languages

```dart
// lab/solution/lib/exercises/lecture_release.dart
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

French, then Amharic ⇒ Amharic. French, then Swahili ⇒ English.

---

<!-- _class: pause -->

## What is wrong with this?

```dart
Text('${notes.length} notes were deleted from ${folder.name}')
```

…in an app that supports English and Amharic.

---

## Checking a machine translation

You are the expert in Amharic; the machine is not.

1. **Meaning** — read the `description`: "Free" = costs nothing, not "empty"
2. **Natural** — the same words and form of address as the rest of the app
3. **Placeholders** — `{title}` stays `{title}`
   - translated name ⇒ `flutter gen-l10n` stops
   - dropped placeholder ⇒ compiles; only a test or a reader finds it
4. **Plurals** — `other` is required; the number still appears
5. **Length** — check the screen

---

<!-- _class: lead -->

# 5 · Accessibility

---

## Group what belongs together

```dart
// lab/solution/lib/exercises/lecture_release.dart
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

No `excludeSemantics` ⇒ read twice. No `onTap` ⇒ a button that cannot be pressed.
In an app the label is **localised** — a screen reader in Amharic should not read English.

---

## The rest of the essentials

- every `IconButton` has a **`tooltip`** (which is its semantic label)
- meaningful images have a `semanticLabel`; decoration is excluded
- tap targets at least **48 dp**
- **colour is never the only signal** — the board shows a letter as well as a colour
- the layout survives a **2× system font**

---

## Four lines that check three of them

```dart
// lab/solution/test/accessibility_test.dart
final handle = tester.ensureSemantics();

await expectLater(tester, meetsGuideline(textContrastGuideline));
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

handle.dispose();
```

They do not know whether a label is in the wrong language, whether the order makes sense, or whether information is missing.

---

## Auditing with TalkBack

Do the user's task on each screen, then check:

**labels · focus order · contrast · touch targets · text scale 200 % · colour as the only signal**

| Severity | Meaning |
|---|---|
| **Blocks use** | the user cannot finish the task |
| **Makes use harder** | the user finishes, with effort or a guess |
| **Minor** | noticed, but it does not slow the user down |

Fix the most severe first. No device ⇒ guideline tests + a 2× font test, and say what they leave out.

---

## Lab topics

1. Translate ten messages yourself, then compare with a machine translation
2. The locale fallback: tests first
3. The event card's semantics; a TalkBack audit of **your project**
4. Flavours and a signed release APK
5. `RELEASE.md` and `PRIVACY.md` with a data-safety table for **your project**

Checkpoints after tasks 2 and 5. Tasks 3 and 5 are work your project needs. **Final submission is on Wednesday 30 December 2026.**

---

## The project

- **Submission** on Wednesday 30 December 2026: tag `final`, signed build attached
- **Presentations** next week — 12 minutes, every member speaks
- Read `project/rubric.md` and `project/presentation-guidelines.md` again now

---

<!-- _class: lead -->
<!-- _paginate: false -->

# Thank you

Notes, lab and quiz: github.com/betsegawlemma/mobile-application-development-course
