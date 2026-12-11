# Registered events: where to store them (example answer for lab 8, Task 2b)

This is one good answer, not the only one. See `EXIT_TASK.md`, "Task 2b".

**Decision: a list of event ids in shared_preferences**
(`setStringList('events.registered', ids)`).

**Reason.** The data is small: a student registers for a few events in a
term, and each entry is only an id. The app reads the whole list at once
(to mark the events on the events screen) and never searches or sorts
it. shared_preferences stores a `List<String>` directly, so no table,
migration or file handling is needed.

**What would change my decision.** If the app must also store, for each
registration, the date on which the user registered, a seat number or a
reminder time, the entry is no longer one string. Then I would add a
`Registrations` table to the drift database (event id as the primary
key, plus those columns), because a table holds several fields per
entry, can be queried by date, and changes one row at a time.

Not a good choice here: a file. It needs a path, JSON encoding and error
handling for a value that preferences already store.

**Follow-up question for the TA:** *what if the app must also show the
date on which the user registered?* A good answer moves to a table (or
to a JSON value per event, with a reason why that is still small enough).
