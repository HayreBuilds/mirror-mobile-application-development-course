import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/app_exception.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/lost_item.dart';

part 'lost_found_repository.g.dart';

abstract interface class LostFoundRepository {
  /// Live list of posts, newest first. Firestore pushes a new list on
  /// every change, from any device.
  Stream<List<LostItem>> watchItems();

  Future<void> add(LostItem item);
  Future<void> updateStatus(String id, ItemStatus status);
  Future<void> delete(String id);
}

class FirestoreLostFoundRepository implements LostFoundRepository {
  FirestoreLostFoundRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const collection = 'lost_found';

  CollectionReference<Map<String, dynamic>> get _items =>
      _firestore.collection(collection);

  // TODO(lab): Task 3 — implement the four methods of the interface above.
  // The requirement is in lab/README.md, Task 3, and
  // test/features/lost_found/lost_found_repository_test.dart is the
  // contract. Use _toDomain and _toMap, and keep every write inside _guard.
  @override
  Stream<List<LostItem>> watchItems() {
    // Placeholder that keeps the helpers referenced; replace in Task 3.
    return _items.snapshots().map(
      (s) => [for (final d in s.docs) _toDomain(d)],
    );
  }

  @override
  Future<void> add(LostItem item) => _guard(() async {
    debugPrint('would write ${_toMap(item)}');
  });

  @override
  Future<void> updateStatus(String id, ItemStatus status) =>
      _guard(() async {});

  @override
  Future<void> delete(String id) => _guard(() async {});

  static LostItem _toDomain(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final status = ItemStatus.values
        .where((s) => s.name == data['status'])
        .firstOrNull;
    if (status == null) {
      throw FormatException('Unknown status ${data['status']}');
    }
    return LostItem(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      status: status,
      authorUid: data['authorUid'] as String? ?? '',
      authorName: data['authorName'] as String? ?? '',
      // Firestore stores times as Timestamp, not DateTime.
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      photoUrl: data['photoUrl'] as String?,
    );
  }

  static Map<String, dynamic> _toMap(LostItem item) => {
    'title': item.title,
    'description': item.description,
    'status': item.status.name,
    'authorUid': item.authorUid,
    'authorName': item.authorName,
    'createdAt': Timestamp.fromDate(item.createdAt),
    if (item.photoUrl != null) 'photoUrl': item.photoUrl,
  };

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'permission-denied' => const ValidationException(
          'You can only change your own posts',
        ),
        'unavailable' => const NetworkException('No connection to Firestore'),
        _ => ServerException(0, e.message ?? 'Firestore error (${e.code})'),
      };
    }
  }
}

@riverpod
LostFoundRepository lostFoundRepository(Ref ref) =>
    FirestoreLostFoundRepository(FirebaseFirestore.instance);

/// The board as a live stream. Watching it in a widget gives an
/// AsyncValue that updates whenever anyone changes the collection.
@riverpod
Stream<List<LostItem>> lostFoundItems(Ref ref) =>
    ref.watch(lostFoundRepositoryProvider).watchItems();

/// Actions that need the signed-in user.
@riverpod
class LostFoundActions extends _$LostFoundActions {
  @override
  void build() {}

  Future<void> post({
    required String title,
    required String description,
    required ItemStatus status,
    DateTime? now,
  }) async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) throw const ValidationException('Sign in to post');
    await ref
        .read(lostFoundRepositoryProvider)
        .add(
          LostItem(
            id: '',
            title: title.trim(),
            description: description.trim(),
            status: status,
            authorUid: user.uid,
            authorName: user.displayName.isEmpty
                ? user.email
                : user.displayName,
            createdAt: now ?? DateTime.now(),
          ),
        );
  }

  Future<void> setStatus(String id, ItemStatus status) =>
      ref.read(lostFoundRepositoryProvider).updateStatus(id, status);

  Future<void> remove(String id) =>
      ref.read(lostFoundRepositoryProvider).delete(id);
}
