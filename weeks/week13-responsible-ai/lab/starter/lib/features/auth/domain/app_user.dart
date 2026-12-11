import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';

/// The signed-in user as the app needs it. Firebase's `User` stays in the
/// data layer, like dio's types in week 9.
@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String uid,
    required String email,
    @Default('') String displayName,
  }) = _AppUser;

  const AppUser._();

  String get initials {
    final source = displayName.isNotEmpty ? displayName : email;
    final parts = source
        .trim()
        .split(RegExp(r'[\s@.]+'))
        .where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
