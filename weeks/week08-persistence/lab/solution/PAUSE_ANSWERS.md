# Week 8 — answers to the lecture pause questions

For the instructor. These answers are not in the speaker notes of
`slides.md`, because students can read the speaker notes before the
lecture. Ask students to write their prediction on paper (or vote by show
of hands) before you reveal the answer.

1. **What goes wrong?** (`ListDensity.compact.index` stored with
   `setInt`; the next release inserts `cosy` in the middle of the enum) —
   the stored value is `1`. In the new enum, index 1 is `cosy`, so the
   user who chose *compact* now sees *cosy*, and no error is reported.
   Storing the name (`'compact'`) keeps the choice; an unknown name falls
   back to the default (see `ReadingPrefsStore.load`).
2. **Which lines run?** (`schemaVersion` 3 with the steps `from < 2` and
   `from < 3`) — Phone A (version 1): both steps, `isRead` first, then
   `tag`. Phone B (version 2): only the `tag` step. Phone C (new
   install): neither; `onCreate` runs and creates the table with every
   column. (Verified with drift 2.31.0 on databases created at version 1
   and version 2, as in the live coding.)
3. **How many loads?** (`ReloadingTipScreen`; the user taps *Useful* three
   times) — four: one when the screen is first built and one for each
   `setState`, because each `build` creates a new future. The text stays
   on screen (a new future keeps the old snapshot's data while it
   waits), so the extra loads are easy to miss. With the
   future created in `initState` (`ReadingTipScreen`) it is one. (Verified
   by the tests *ReloadingTipScreen loads again on every rebuild* and
   *ReadingTipScreen loads once, whatever rebuilds* in
   `test/exercises/lecture_persistence_test.dart`.)
