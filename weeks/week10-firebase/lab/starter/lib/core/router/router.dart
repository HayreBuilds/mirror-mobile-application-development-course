import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/check_in/presentation/check_in_screen.dart';
import '../../features/events/presentation/event_detail_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/events/presentation/new_event_screen.dart';
import '../../features/lost_found/presentation/lost_found_screen.dart';
import '../../features/lost_found/presentation/new_lost_item_screen.dart';
import '../../features/notes/presentation/note_editor_screen.dart';
import '../../features/notes/presentation/notes_screen.dart';
import '../../features/playground/presentation/gesture_playground_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../presentation/about_screen.dart';
import 'app_shell.dart';

part 'router.g.dart';

/// Route paths in one place so screens never hard-code strings twice.
abstract final class Routes {
  static const events = '/events';
  static const newEvent = '/events/new';
  static const eventDetail = '/events/:id';
  static const notes = '/notes';
  static const newNote = '/notes/new';
  static const noteDetail = '/notes/:id';
  static const lostFound = '/lost-found';
  static const newLostItem = '/lost-found/new';
  static const signIn = '/sign-in';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const checkIn = '/check-in';
  static const playground = '/playground';
  static const settings = '/settings';
  static const about = '/about';

  static String eventDetailFor(String id) => '/events/$id';
  static String noteFor(String id) => '/notes/$id';
}

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// The router as a provider: screens can be given providers, and tests can
/// override the initial location.
///
/// Since week 10 it also redirects: the lost-and-found routes require a
/// signed-in user. `refreshListenable` is not needed — the provider is
/// rebuilt when the auth state changes, which rebuilds the router.
@riverpod
GoRouter router(Ref ref) {
  final signedIn = ref.watch(authStateProvider).value != null;
  return createRouter(signedIn: signedIn);
}

GoRouter createRouter({
  String initialLocation = Routes.events,
  bool signedIn = false,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    redirect: (context, state) {
      // TODO(lab): Task 4 — return a new location, or null for no redirect.
      // The behaviours to implement (the lost-and-found routes start with
      // Routes.lostFound; sign-in is Routes.signIn):
      //   1. signed out, a lost-and-found route shows the sign-in screen;
      //   2. after signing in, the user lands on the board;
      //   3. a signed-out user who opened a lost-and-found page, then signs
      //      in, returns to that page (hint: a query parameter);
      //   4. signing out while on the board shows the sign-in screen.
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.events,
                builder: (context, state) => const EventsScreen(),
                routes: [
                  // 'new' before ':id', or "new" would be read as an id.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const NewEventScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        EventDetailScreen(eventId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.notes,
                builder: (context, state) => const NotesScreen(),
                routes: [
                  // Order matters: 'new' must come before ':id' or "new"
                  // would be captured as an id.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const NoteEditorScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        NoteEditorScreen(noteId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.lostFound,
                builder: (context, state) => const LostFoundScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const NewLostItemScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => EditProfileScreen(
                      initialName: state.uri.queryParameters['name'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.checkIn,
        builder: (context, state) => const CheckInScreen(),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: Routes.playground,
        builder: (context, state) => const GesturePlaygroundScreen(),
      ),
      GoRoute(
        path: Routes.about,
        builder: (context, state) => const AboutScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(child: Text('No route for ${state.uri}')),
    ),
  );
}
