# Week 14 quiz — self-check

Answer on paper, without running code and before you open the answers or
any tool. Then open each answer to check. Week 14 is examined in the
final exam. Item 15 is marked as an exam-style question: it has the form
of a part of the final exam (`syllabus/exams.md`).

**1.** Why does each flavour get its own `applicationIdSuffix`?

<details><summary>Answer</summary>
So the development, staging and production builds have different
application ids and can be installed on the same device at the same
time.
</details>

**2.** What happens if you lose the keystore used to sign a published
app?

<details><summary>Answer</summary>
The app can never be updated. You would have to publish a new app with a
new application id and a new listing, and existing users would not
receive it as an update.
</details>

**3.** Name two files that must never be committed for a release build.

<details><summary>Answer</summary>
The keystore (`*.jks` / `*.keystore`) and `android/key.properties`
(which holds its passwords).
</details>

**4.** Why build an app bundle rather than an APK for Play?

<details><summary>Answer</summary>
Play requires it and builds the per-device APKs itself, so each user
downloads only the code and resources their device needs.
</details>

**5.** Find the error:
```dart
Text('${notes.length} notes')
```
in an app that supports English and Amharic.

<details><summary>Answer</summary>
A concatenated sentence cannot be translated correctly: plural rules and
word order differ between languages. Use an ARB message with an ICU
plural and a placeholder.
</details>

**6.** Why does the template ARB file need a `description` for every
message?

<details><summary>Answer</summary>
A translator sees the string without its context; the description says
where it appears and what it means, which is what makes an accurate
translation possible.
</details>

**7.** A device set to French shows Amharic. What is missing?

<details><summary>Answer</summary>
A `localeResolutionCallback`. Without it, an unsupported language falls
back to `supportedLocales.first`, which is Amharic because the generated
list is alphabetical.
</details>

**8.** Why wrap an event card in a single `Semantics` node?

<details><summary>Answer</summary>
So a screen reader announces one meaningful sentence instead of reading
the date, title, venue and badge as separate fragments.
</details>

**9.** Which accessibility problems do the `meetsGuideline` checks find,
and which do they not?

<details><summary>Answer</summary>
They find low text contrast, tap targets that are too small and
unlabelled tappable controls. They do not judge whether the reading
order or the labels make sense — that needs a real screen reader.
</details>

**10.** Name two things that must be done before the first public
release that are easy to postpone.

<details><summary>Answer</summary>
Any two of: connecting crash reporting, publishing a privacy policy,
completing the data safety form honestly, testing from an internal
testing track, backing up the keystore, keeping the obfuscation symbols.
</details>

**11.** Trace the lecture example `pickPreferredLocale` (it returns the
first preferred language whose language code is supported, otherwise
`fallback`). `supported` is `[Locale('am'), Locale('en')]`. What does
each call return?

```dart
pickPreferredLocale([const Locale('sw'), const Locale('am', 'ET')], supported); // (a)
pickPreferredLocale([const Locale('en', 'GB'), const Locale('am')], supported); // (b)
pickPreferredLocale(null, supported);                                          // (c)
pickPreferredLocale([const Locale('fr')], supported,
    fallback: const Locale('am'));                                             // (d)
```

<details><summary>Answer</summary>
(a) `Locale('am')` — Swahili is not supported; `am_ET` matches `am` on
the language code, and the supported locale (without the country) is
returned.
(b) `Locale('en')` — the first preferred language wins, even though
Amharic is also in the list.
(c) `Locale('en')` — no list, so the default fallback.
(d) `Locale('am')` — nothing matches, and the caller chose Amharic as
the fallback.
</details>

**12.** A classmate pasted a machine translation into `app_am.arb`:

```json
"notesDeleted": "«{ርዕስ}» ተሰርዟል",
"notesCount": "{count, plural, =0{ምንም ማስታወሻዎች የሉም} =1{1 ማስታወሻ} other{ማስታወሻዎች}}"
```

The machine said: "All placeholders and the plural structure have been
kept." For each line, say what is wrong and what finds it: `flutter
gen-l10n`, a test, or only a reader.

<details><summary>Answer</summary>
`notesDeleted`: the placeholder name was translated. The method's
parameter is `title`, so `{ርዕስ}` is not a placeholder; `flutter
gen-l10n` stops with an "ICU Lexing Error". Found by the tool.
`notesCount`: the number was dropped from `other`, so 5 notes and 12
notes read the same. `flutter gen-l10n` accepts it; a test that checks
`am.notesCount(5)` contains `5` fails, or a careful reader sees it.
The machine's sentence is false; checking its claim is part of the work.
</details>

**13.** An app writes this map to Firestore for each post, and keeps the
user's drafts in a local drift database:

```dart
{'title': ..., 'description': ..., 'authorUid': ..., 'photoUrl': ...}
```

Its data-safety table says: *User id — collected. Photos — not
collected. Drafts — collected.* Which two rows are wrong, and why?

<details><summary>Answer</summary>
*Photos — not collected* is wrong: a photo is uploaded and its URL is
stored with the post, so it leaves the phone. *Drafts — collected* is
wrong: drafts stay in the local database, and "collected" means the data
leaves the phone. *User id — collected* is right (`authorUid`).
</details>

**14.** Put these lines in order to make a widget test that checks that
the room card has a label for its tap target. One line is not needed.

```dart
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
});
  final handle = tester.ensureSemantics();
  handle.dispose();
testWidgets('the room card has a labelled tap target', (tester) async {
  expect(tester, meetsGuideline(labeledTapTargetGuideline));
  await tester.pumpWidget(app);
```

<details><summary>Answer</summary>

```dart
testWidgets('the room card has a labelled tap target', (tester) async {
  final handle = tester.ensureSemantics();
  await tester.pumpWidget(app);
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  handle.dispose();
});
```

The `expect` line is not needed: `meetsGuideline` is an asynchronous
check, so it needs `await expectLater`. Semantics must be turned on
before the widget is built, and turned off at the end.
</details>

**15.** *(Exam-style question.)* Your group wants 40 students in your
department to use your app for two weeks after the course. Nobody in the
group has paid for a Google Play developer account.

(a) Choose between a Play closed test (after registering an account)
and sharing the signed APK directly. Give two reasons for your choice
and one risk of it.

(b) For the risk you named, describe one thing you would do to reduce
it.

(c) Whichever you choose, name one file that must never be lost, and
what happens if it is.

<details><summary>Answer</summary>
(a) Several answers earn full marks if the reasons are correct. **APK
shared directly:** no fee and no account; it can start at once; it works
for users without a Google account. Risk: users must allow "install
unknown apps"; a changed copy can be shared under the app's name; there
are no automatic updates. **Play closed test:** installation and updates
through the store; no "unknown apps" setting; crash reports in the Play
Console; it also starts the 12-tester, 14-day test a new personal
account needs before production (at the time of writing). Risk: the
registration fee and a card; the testers must join with a Google
account.

(b) For example: publish the APK's SHA-256 checksum on the group's page
and tell users to compare it; announce each new version in one channel
and sign it with the same key; for Play, collect the testers' emails
early.

(c) The keystore (and its passwords). If it is lost, no update can be
installed over the existing app: users must uninstall and install a new
app with a new application id.
</details>

**16.** Why is "the guideline tests pass" not enough to say that a screen
is accessible? Give two problems they cannot find.

<details><summary>Answer</summary>
They check contrast, tap-target size and whether tappable controls have
a label. They cannot know whether a label is correct or in the user's
language, whether the reading order makes sense, whether a part is read
twice, whether information is missing from a label (for example "Free"
removed from a card), whether colour is the only signal, or whether a
gesture such as drag-and-drop has another way to do the same thing.
They also skip a tap target at the edge of the screen.
</details>

**17.** In an audit, a student writes: *"The Save button has no label;
TalkBack reads 'button'. Severity: minor."* Do you agree with the
severity? Why?

<details><summary>Answer</summary>
No. A screen-reader user cannot know which button saves, so they may
not be able to finish the task: "blocks use" (or at least "makes use
harder" if the screen has only one button and its position makes it
clear). Severity depends on whether the user can still finish the task,
not on how small the fix is.
</details>

## Questions from earlier weeks

**18.** *(Week 11.)* A user tapped "Don't allow" twice for the camera,
and `permission_handler` now reports `permanentlyDenied`. What can the
app still do, and what must it not do?

<details><summary>Answer</summary>
It cannot show the system dialog again. It can explain why the camera
is needed and offer a button that calls `openAppSettings()`, and it must
keep the rest of the feature usable (for example, choose a photo from
the gallery or post without one). It must not ask in a loop or block
the screen.
</details>

**19.** *(Week 13.)* Campus Companion switches from `StubSummariser` to
`CloudSummariser`, whose `sendsDataOffDevice` is `true`. What changes in
the data-safety table, and what must the app do before it sends a note?

<details><summary>Answer</summary>
The note text now leaves the phone, so it must appear as collected (or
shared, if a third-party AI provider receives it; check the store's
definition), with the purpose, and the privacy policy must name the
provider. Before sending, the app asks for consent and sends nothing if
the user declines; every result is labelled as machine-made.
</details>
