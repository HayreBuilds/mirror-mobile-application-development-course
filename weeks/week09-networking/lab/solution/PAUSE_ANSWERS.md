# Week 9 — answers to the lecture pause questions

For the instructor. These answers are not in the speaker notes of
`slides.md`, because students can read the speaker notes before the
lecture. Ask students to write their prediction on paper (or vote by show
of hands) before you reveal the answer.

1. **Which exception, and what should the UI do?**
   1. Aeroplane mode is on — `NetworkException` (a connection error);
      say that the server cannot be reached and offer *Retry*.
   2. The title was empty and the server rejected it —
      `ValidationException` (422); show the server's message next to the
      field; do not retry, because the same request fails again.
   3. The event was deleted by someone else a second ago —
      `NotFoundException` (404); say that the event no longer exists and
      refresh the list. In `fetchById` it is `null`, not an exception.
   4. The API now sends `"start": 1762329600` — `ParseException` (the
      cast to `String` fails with a `TypeError`, which `_guard`
      converts); it is a bug or a contract change: log it and show a
      general message. Retrying does not help.
2. **Request or mapping?** (status 200, a body without `items`, the
   screen says *Unexpected response shape*) — the request is right: the
   server answered 200 as the contract promises (step 4 of the
   procedure). The error is in the app's mapping, or the app asked the
   wrong endpoint: `EventPageDto.fromJson` expects `items`. Steps 1 and 3
   show it: the log has `statusCode: 200`, and `curl -i` on the same URL
   shows the same body. This is what students see in lab Task 4b when
   `fetchAll` requests `/slow?seconds=3` (verified: *Unexpected response
   shape: type 'Null' is not a subtype of type 'List<dynamic>' in type
   cast*).
