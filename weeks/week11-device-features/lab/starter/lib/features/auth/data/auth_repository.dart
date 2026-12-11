import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/app_exception.dart';
import '../domain/app_user.dart';

part 'auth_repository.g.dart';

/// What the app needs from authentication. Firebase is one
/// implementation; a test uses a fake.
abstract interface class AuthRepository {
  /// Emits the current user, or null when signed out. Firebase pushes a
  /// new value on sign-in, sign-out and token refresh.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> register({
    required String email,
    required String password,
    required String displayName,
  });
  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.authStateChanges().map(_toDomain);

  @override
  AppUser? get currentUser => _toDomain(_auth.currentUser);

  @override
  Future<AppUser> signIn({required String email, required String password}) {
    return _guard(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _toDomain(credential.user)!;
    });
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    required String displayName,
  }) {
    return _guard(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user!.updateDisplayName(displayName.trim());
      await credential.user!.reload();
      return AppUser(
        uid: credential.user!.uid,
        email: email.trim(),
        displayName: displayName.trim(),
      );
    });
  }

  @override
  Future<void> signOut() => _auth.signOut();

  static AppUser? _toDomain(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  /// Firebase reports problems as codes; turn them into the app's own
  /// exceptions with messages people can act on.
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'invalid-email' => const ValidationException(
          'That email address is not valid',
        ),
        'email-already-in-use' => const ValidationException(
          'An account with that email already exists',
        ),
        'weak-password' => const ValidationException(
          'Choose a password of at least six characters',
        ),
        'user-disabled' => const ValidationException(
          'This account has been disabled',
        ),
        'invalid-credential' || 'wrong-password' || 'user-not-found' =>
          const ValidationException('Wrong email or password'),
        'too-many-requests' => const ServerException(
          429,
          'Too many attempts. Try again later.',
        ),
        'network-request-failed' => const NetworkException(
          'No connection to Firebase',
        ),
        _ => ServerException(
          0,
          e.message ?? 'Authentication failed (${e.code})',
        ),
      };
    }
  }
}

@riverpod
AuthRepository authRepository(Ref ref) =>
    FirebaseAuthRepository(FirebaseAuth.instance);

/// The current user as a stream provider: every widget that watches it
/// rebuilds on sign-in and sign-out.
@riverpod
Stream<AppUser?> authState(Ref ref) =>
    ref.watch(authRepositoryProvider).authStateChanges();
