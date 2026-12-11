# Saved assistant explanation

**Prompt (sent after answer 2):** Explain what `ref.watch` and `ref.read`
do in your notifier, and what `AsyncValue.guard` does. Number the
sentences.

---

**Answer:**

Good question — these three are the heart of the notifier.

1. In `build`, `ref.watch(roomsRepositoryProvider)` makes the notifier
   depend on the repository provider: if that provider changes, `build`
   runs again and the rooms are loaded again.
2. In `refresh`, the code uses `ref.read`, because a method that runs
   once, in response to an action, needs the current value and not a
   subscription.
3. `AsyncValue.guard` runs the function you give it and catches any
   error, so `state` becomes an `AsyncError` that the screen can
   show.
4. `AsyncValue.guard` also rethrows the error afterwards, so the code
   that calls `refresh()` must wrap the call in `try` and `catch`.
5. Setting `state = const AsyncLoading()` first lets the screen show a
   progress indicator while the new request runs.
6. Because the provider is generated with `@riverpod` and not marked
   `keepAlive`, Riverpod disposes it when nothing listens to it any
   more. That is why the test calls `container.listen`.
