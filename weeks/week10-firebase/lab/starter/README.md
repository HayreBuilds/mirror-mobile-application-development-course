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
# from the repository root, start the API first: (cd backend && dart run bin/server.dart)
flutter run            # Android emulator or device (web no longer supported from week 8)
# physical phone: flutter run --dart-define=API_URL=http://<your-ip>:8080
flutter test
flutter analyze --fatal-infos
dart run build_runner build -d   # only after editing @riverpod / @freezed files
```

## Current state

**End of week 9** — the events feed comes from the REST backend in `backend/` (repository root) (dio, DTOs, sealed `AppException`, paging) with create, delete and pull-to-refresh; notes remain in SQLite. Start the backend before running the app.
