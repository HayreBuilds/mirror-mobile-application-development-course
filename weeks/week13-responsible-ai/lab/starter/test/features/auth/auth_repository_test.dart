import 'package:campus_companion/core/network/app_exception.dart';
import 'package:campus_companion/features/auth/data/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _ThrowingAuth extends Mock implements FirebaseAuth {}

void main() {
  group('FirebaseAuthRepository with a fake FirebaseAuth', () {
    test(
      'register creates a user and reports it as the current user',
      () async {
        final auth = MockFirebaseAuth();
        final repo = FirebaseAuthRepository(auth);

        final user = await repo.register(
          email: 'sara@aau.edu.et',
          password: 'secret123',
          displayName: 'Sara Bekele',
        );

        expect(user.email, 'sara@aau.edu.et');
        expect(user.displayName, 'Sara Bekele');
        expect(repo.currentUser?.uid, user.uid);
      },
    );

    test('authStateChanges emits null after sign-out', () async {
      final auth = MockFirebaseAuth(signedIn: true);
      final repo = FirebaseAuthRepository(auth);

      expect(repo.currentUser, isNotNull);
      final states = repo.authStateChanges();

      await repo.signOut();

      await expectLater(states, emitsThrough(isNull));
    });

    test('signIn returns the stored user', () async {
      // MockFirebaseAuth signs in whichever user it was given.
      final auth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: 'u1',
          email: 'sara@aau.edu.et',
          displayName: 'Sara Bekele',
        ),
      );
      final repo = FirebaseAuthRepository(auth);

      final user = await repo.signIn(
        email: 'sara@aau.edu.et',
        password: 'secret123',
      );

      expect(user.uid, 'u1');
      expect(user.email, 'sara@aau.edu.et');
      expect(user.initials, 'SB');
    });
  });

  group('error mapping', () {
    setUpAll(() {
      registerFallbackValue('');
    });

    Future<void> expectMapped(String code, Matcher matcher) async {
      final auth = _ThrowingAuth();
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: code, message: 'raw message'));

      await expectLater(
        () =>
            FirebaseAuthRepository(auth).signIn(email: 'a@b.et', password: 'x'),
        throwsA(matcher),
      );
    }

    test('wrong credentials become a ValidationException', () async {
      await expectMapped(
        'invalid-credential',
        isA<ValidationException>().having(
          (e) => e.message,
          'message',
          'Wrong email or password',
        ),
      );
    });

    test('a weak password becomes a ValidationException', () async {
      await expectMapped('weak-password', isA<ValidationException>());
    });

    test('no network becomes a NetworkException', () async {
      await expectMapped('network-request-failed', isA<NetworkException>());
    });

    test('too many requests becomes a ServerException', () async {
      await expectMapped('too-many-requests', isA<ServerException>());
    });

    test('an unknown code still produces an AppException', () async {
      await expectMapped('something-new', isA<AppException>());
    });
  });
}
