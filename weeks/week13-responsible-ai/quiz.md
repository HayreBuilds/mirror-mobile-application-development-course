# Week 13 quiz — self-check

Answer on paper, without running code and before you open the answers or
any tool. Then open each answer to check. Week 13 is examined in the
final exam. Item 14 is marked as an exam-style question: it has the form
of a part of the final exam (`syllabus/exams.md`).

**1.** Name the most common way AI-generated Flutter code fails, and how
you detect it.

<details><summary>Answer</summary>
Invented or outdated APIs — methods and classes that do not exist in
your version. Detected by the analyser and by checking each unfamiliar
name in the package documentation or source.
</details>

**2.** You paste a lab's test file into an assistant, and it returns code
that passes. The tests are green. Name one thing you still do not know
about your own skill, and one way to find out.

<details><summary>Answer</summary>
You do not know whether you could write the code yourself, or whether
you understand why it passes. To find out: close the assistant and write
it again from memory; predict what it does for an unusual input and then
run it; change one requirement and change the code; or explain each line
to a classmate or the TA. (And in a lab, this is the lab's work: the
task exists so that you practise it.)
</details>

**3.** List three things you must never paste into an assistant.

<details><summary>Answer</summary>
Any three of: API keys and other secrets, `google-services.json` or
service-account files, real personal data, code you are not allowed to
share, exam or quiz questions.
</details>

**4.** An assistant wrote this for "save the note":

```dart
Future<void> save(Note note) async {
  try {
    await ref.read(notesRepositoryProvider).saveNote(note);
  } catch (_) {}
}
```

Our `NotesRepository` has `upsert`, not `saveNote`. Find the two
errors, and say how you would detect each one without running the app.

<details><summary>Answer</summary>
(1) `saveNote` is an invented method: `flutter analyze` reports that it
is not defined for `NotesRepository`; you can also read the interface.
(2) `catch (_) {}` hides every failure: the user is told nothing when the
save fails, and the note is lost without a message. The analyser does not
report it; you find it by reading (checklist item 7) and with a test whose
fake repository throws and which expects an error to be shown or passed
on.
</details>

**5.** Why does the app depend on a `Summariser` interface rather than
on a specific provider?

<details><summary>Answer</summary>
So the implementation — stub, on-device or cloud — can be swapped in one
line, the feature can be tested with no account or network, and no
vendor is fixed in the UI.
</details>

**6.** Give two reasons to prefer on-device inference for a student
project.

<details><summary>Answer</summary>
Any two of: the text never leaves the phone (privacy), no cost per use,
it works offline, latency is predictable.
</details>

**7.** Why must an API key never be shipped inside the app?

<details><summary>Answer</summary>
A client binary can be read, so the key can be extracted and used at
your expense. Calls should go through your own server, which holds the
key and can limit the number of requests.
</details>

**8.** What is prompt injection? The lab keeps the instruction and the
note in separate messages. Does that stop prompt injection? What else
must the app do?

<details><summary>Answer</summary>
Text supplied by a user (or a document) that contains instructions aimed
at the model. Keeping the instruction in a `system` message and the note
in a separate `user` message reduces the risk, but does not remove it:
the model may still follow the note. The app must also treat the output
as untrusted: show it, and never act on it without the user confirming.
</details>

**9.** Why is the disclosure shown next to the summary rather than in a
settings page?

<details><summary>Answer</summary>
Because the person reading the text is the one who needs to know it was
produced by a machine and should be checked; a setting is not read at
the moment it matters.
</details>

**10.** A summary contains a fact that is not in the note. Name two
things the app should do about it.

<details><summary>Answer</summary>
Any two of: instruct the model not to add information; label the output
and tell the user to check it; never replace the user's text
automatically; and, for anything with serious consequences, show the
source next to the output.
</details>

**11.** Trace the offline stub. What does each call return? (Keywords
have at least four letters, are counted over the whole note in lower
case, and the most frequent come first; equal counts are in alphabetical
order.)

```dart
const text = 'Exam moved to Friday. Library opens early on Friday!';
await const StubSummariser(maxWords: 4).summarise(text);   // (a)
await const StubSummariser(maxWords: 3).summarise(text);   // (b)
```

(c) What is the first sentence of `'ፈተናው ዓርብ ነው።ቤተ መጻሕፍት ይከፈታል።'`?

<details><summary>Answer</summary>
(a) `Exam moved to Friday. (about: friday, early, exam)` — the first
sentence has four words, so it is not cut; `friday` occurs twice, then
`early` and `exam` come first in alphabetical order among the words that
occur once.
(b) `Exam moved to… (about: friday, early, exam)` — the first three
words and an ellipsis.
(c) `ፈተናው ዓርብ ነው።` — the Ethiopic full stop ends a sentence even
without a space after it.
</details>

**12.** An assistant's explanation of a notifier says: *"`AsyncValue.guard`
catches the error and sets the state to `AsyncError`. It also rethrows the
error afterwards, so the caller must wrap the call in `try` and `catch`."*
How would you check the second sentence without asking another
assistant? Is it true?

<details><summary>Answer</summary>
Read `guard` in the package source
(`~/.pub-cache/hosted/pub.dev/riverpod-3.2.1/lib/src/core/async_value.dart`):
it returns `AsyncValue.error(err, stack)` from the `catch`. Or write a
small test: a fake repository that throws, call `refresh()`, and check
that the call completes and the state has an error. The sentence is
false: `guard` does not rethrow (unless you pass a `test` function that
returns false for that error).
</details>

**13.** Put these lines in order to make the `refresh` method of a
notifier that reloads the free rooms. One line is not needed.

```dart
  );
}
  state = const AsyncLoading();
    () => ref.read(roomsRepositoryProvider).fetchFreeRooms(),
Future<void> refresh() async {
  ref.watch(roomsRepositoryProvider).fetchFreeRooms();
  state = await AsyncValue.guard(
```

<details><summary>Answer</summary>

```dart
Future<void> refresh() async {
  state = const AsyncLoading();
  state = await AsyncValue.guard(
    () => ref.read(roomsRepositoryProvider).fetchFreeRooms(),
  );
}
```

The `ref.watch` line is not needed: a method that runs once, in response
to an action, uses `ref.read`; `ref.watch` belongs in `build`.
</details>

**14.** *(Exam-style question.)* Campus Companion will translate event
descriptions into Amharic. Option A is an on-device model that adds
about 40 MB to the app. Option B is a cloud model reached through the
team's own server.

(a) Choose one option. Give two reasons for it and one reason against
the option you rejected.

(b) The cloud provider's prices are **invented for this question**:
$1.00 for one million input tokens and $4.00 for one million output
tokens. 500 students each translate 3 descriptions a day, for 30 days. A
description is about 200 tokens in, and the translation is about 250
tokens out. What does option B cost per month? Show the calculation.

(c) What does the user see when the translation fails?

<details><summary>Answer</summary>
(a) Several answers earn full marks if the reasons are correct. For
example, **option B**: the descriptions are public, so privacy matters
less than for notes; a cloud model is likely to translate Amharic
better; the app stays small. Against A: 40 MB is a large download on a
slow connection. Or **option A**: works offline, no cost per use, no
text leaves the phone. Against B: it needs a network, and it costs money
every month.

(b) Uses: 500 × 3 × 30 = 45,000. Input: 45,000 × 200 = 9,000,000 tokens
→ 9 × $1.00 = $9.00. Output: 45,000 × 250 = 11,250,000 tokens →
11.25 × $4.00 = $45.00. Total **$54.00 per month** (plus the server).

(c) The original description, unchanged, with a short message such as
"Translation is not available now. Try again later." and a button to try
again. The translation never replaces the description silently, and a
translation that does appear is labelled as machine-made.
</details>

**15.** A classmate says: "The assistant's code passed `flutter analyze`
and all its own tests, so I kept it." Give one kind of error that this
cannot find.

<details><summary>Answer</summary>
Any one of: an error that is caught and hidden (`catch (_) {}` or
returning an empty list on failure), because the analyser cannot judge
it and the answer's own tests may expect it; a wrong requirement (the
tests check what the assistant thought you wanted); a false explanation;
a security or privacy problem (a key in the code, data sent without
consent); a Riverpod 2 pattern that still compiles with the legacy
import.
</details>

## Questions from earlier weeks

**16.** *(Week 9.)* `AppException.fromDio` receives a `DioException` of
type `badResponse` with status code 503. Which `AppException` does it
return, and what can the UI do with it?

<details><summary>Answer</summary>
A `ServerException` with status code 503 (any status that is not 404,
400 or 422 becomes a `ServerException`). The UI shows its `message` and
offers to try again; it never needs to know about dio.
</details>

**17.** *(Week 5.)* Why does a widget use `ref.watch` in `build` but
`ref.read` in an `onPressed` callback?

<details><summary>Answer</summary>
`ref.watch` in `build` subscribes: the widget rebuilds when the
provider's value changes. A callback runs once, when the user taps, and
needs only the current value (often the notifier, to call a method);
watching there would create a subscription at the wrong time.
</details>
