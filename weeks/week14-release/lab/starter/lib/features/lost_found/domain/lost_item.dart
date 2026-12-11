import 'package:freezed_annotation/freezed_annotation.dart';

part 'lost_item.freezed.dart';

enum ItemStatus {
  lost('Lost'),
  found('Found'),
  returned('Returned');

  const ItemStatus(this.label);
  final String label;
}

/// A post on the lost-and-found board.
@freezed
abstract class LostItem with _$LostItem {
  const factory LostItem({
    required String id,
    required String title,
    required String description,
    required ItemStatus status,
    required String authorUid,
    required String authorName,
    required DateTime createdAt,
    String? photoUrl,
    String? placeLabel,
    double? latitude,
    double? longitude,
  }) = _LostItem;

  const LostItem._();

  /// Only the author may edit or delete a post — mirrored by the
  /// Firestore security rules.
  bool isOwnedBy(String? uid) => uid != null && uid == authorUid;

  bool get hasLocation => latitude != null && longitude != null;
}
