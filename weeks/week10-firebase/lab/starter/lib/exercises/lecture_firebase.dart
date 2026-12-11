// Week 10 lecture example: a study-groups board on Cloud Firestore.
//
// It is similar to the lab's lost-and-found repository, but not the same:
// another collection, other fields, another order, another failure type.
// Read it, close it, then write the lab code yourself. The tests are in
// test/exercises/lecture_firebase_test.dart. The app does not use this
// file.
import 'package:cloud_firestore/cloud_firestore.dart';

/// A study group that meets in a room at a given time.
class StudyGroup {
  const StudyGroup({
    required this.id,
    required this.topic,
    required this.room,
    required this.organiserUid,
    required this.organiserName,
    required this.meetsAt,
    this.open = true,
  });

  final String id;
  final String topic;
  final String room;
  final String organiserUid;

  /// Stored in every group (denormalised), so the list needs no second
  /// read to show who organises it.
  final String organiserName;
  final DateTime meetsAt;

  /// False once the organiser closes the group to new members.
  final bool open;
}

/// What can go wrong, in words the screen can show.
sealed class GroupFailure implements Exception {
  const GroupFailure(this.message);
  final String message;

  /// Firestore reports problems as a [FirebaseException] with a `code`.
  static GroupFailure fromFirebase(FirebaseException e) => switch (e.code) {
    'permission-denied' || 'unauthenticated' => const NotAllowed(
      'Only the organiser can change this group',
    ),
    'unavailable' || 'deadline-exceeded' => const NoConnection(
      'No connection to the server. Try again later.',
    ),
    'not-found' => const GroupGone('This group no longer exists'),
    _ => GroupError(e.code, e.message ?? 'Something went wrong'),
  };

  @override
  String toString() => '$runtimeType($message)';
}

final class NotAllowed extends GroupFailure {
  const NotAllowed(super.message);
}

final class NoConnection extends GroupFailure {
  const NoConnection(super.message);
}

final class GroupGone extends GroupFailure {
  const GroupGone(super.message);
}

final class GroupError extends GroupFailure {
  const GroupError(this.code, String message) : super(message);
  final String code;
}

class StudyGroupsRepository {
  StudyGroupsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _groups =>
      _firestore.collection('study_groups');

  /// Every group, the next meeting first. Emits again on every change,
  /// from any device.
  Stream<List<StudyGroup>> watchUpcoming() {
    return _groups
        .orderBy('meetsAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  /// Adds a group and returns the id that Firestore chose.
  Future<String> create(StudyGroup group) => _run(() async {
    final ref = await _groups.add(_toMap(group));
    return ref.id;
  });

  /// Closes the group to new members. Changes one field only.
  Future<void> close(String id) => _run(() async {
    await _groups.doc(id).update({'open': false});
  });

  Future<void> remove(String id) => _run(() async {
    await _groups.doc(id).delete();
  });

  static StudyGroup _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return StudyGroup(
      id: doc.id,
      topic: data['topic'] as String? ?? '',
      room: data['room'] as String? ?? '',
      organiserUid: data['organiserUid'] as String? ?? '',
      organiserName: data['organiserName'] as String? ?? '',
      // Firestore gives back a Timestamp, not a DateTime.
      meetsAt: (data['meetsAt'] as Timestamp).toDate(),
      open: data['open'] as bool? ?? true,
    );
  }

  static Map<String, dynamic> _toMap(StudyGroup group) => {
    'topic': group.topic,
    'room': group.room,
    'organiserUid': group.organiserUid,
    'organiserName': group.organiserName,
    'meetsAt': Timestamp.fromDate(group.meetsAt),
    'open': group.open,
  };

  static Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw GroupFailure.fromFirebase(e);
    }
  }
}
