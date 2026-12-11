# Campus Companion

The running example app for *Mobile Applications Development*. Every lab
modifies this app; this folder always holds the state at the end of the most
recently published week.

## Features and when they arrive

| Feature | Week introduced | Data source |
|---|---|---|
| App shell, theme, home | 1–2 | — |
| Events feed (static) | 3 | in-memory |
| Navigation shell (bottom nav, drawer, tabs) | 4 | — |
| Notes (Riverpod, feature-first) | 5 | in-memory `Notifier` → drift (week 8) |
| Events feed (live) | 9 | REST backend in `backend/` (repository root) |
| Lost & found | 10 | Firebase Auth + Cloud Firestore |
| Photo, location, shake-to-refresh | 11 | device sensors, Firebase Storage |
| AI note summary | 13 | provider-agnostic interface with offline stub |
| Profile, settings, Amharic locale, release build | 14 | shared_preferences |

## Run

```bash
flutter --version      # expect 3.47.7
flutter pub get
flutter run            # Android emulator or device (web no longer supported from week 8)
flutter test
flutter analyze --fatal-infos
dart run build_runner build -d   # only after editing @riverpod / @freezed files
```

## Current state

**End of week 8** — notes persisted in SQLite through drift (schema v2 with a migration) behind `NotesRepository`; settings (theme mode as the plain-Dart `AppThemeMode`, show past events) in shared_preferences; JSON export/import of notes; dates formatted with intl and events sorted by date; About screen loads a bundled JSON file with `FutureBuilder`. Web builds no longer work (drift uses `dart:ffi`). `lib/exercises/` holds the week 8 lecture example (a reading list); it is not carried forward.
