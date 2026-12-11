# Lab 9, Task 7 — example decisions (for TAs)

One acceptable answer. Accept others that are complete and give reasons.

1. **Method.** `Future<void> register(String eventId);` in
   `EventsRepository`. The screen needs to know only that the server
   accepted the registration; `registeredAt` is not shown yet. If the
   screen later shows "Registered on …", return a small `Registration`
   value instead.

2. **What each status becomes.**
   - 201 → the method completes normally.
   - 404 → `NotFoundException` (already mapped by `fromDio`).
   - 409 → a new case `ConflictException` in the sealed `AppException`.
     At present a 409 becomes `ServerException`, which the screens treat as
     "the server is broken". After adding the case, every `switch` over
     `AppException` without a default stops compiling (for example the
     one in `NewEventScreen._save`), so no screen can forget the new
     case. The other option,
     checking `ServerException.statusCode == 409` in the screen, needs no
     new class but puts HTTP knowledge into the UI, and the compiler does
     not help.
   - No connection or a timeout → `NetworkException`.

3. **What the detail screen shows.**
   - 201: a snackbar "You are registered", and the button changes to
     "Registered".
   - 404: "This event no longer exists", and the screen goes back to the
     feed, which refreshes. No *Retry*: the event will not come back.
   - 409: "The event is full". No *Retry*: the same request will be
     refused again.
   - `NetworkException`: "Could not reach the server" with *Retry*,
     because trying again can help.

**If the server later adds 401:** add `NotSignedInException` (or reuse a
case from week 10's auth errors); the compiler lists every `switch` that
must handle it; the detail screen sends the user to the sign-in screen.
