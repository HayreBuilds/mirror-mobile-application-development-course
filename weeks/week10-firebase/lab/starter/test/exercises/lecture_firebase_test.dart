// Tests for the week 10 lecture example. They pass from the start.
import 'package:campus_companion/exercises/lecture_firebase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late StudyGroupsRepository repo;

  StudyGroup studyGroup(String topic, DateTime meetsAt) => StudyGroup(
    id: '',
    topic: topic,
    room: 'Lab 3',
    organiserUid: 'hana',
    organiserName: 'Hana',
    meetsAt: meetsAt,
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = StudyGroupsRepository(firestore);
  });

  test('create stores a Timestamp and returns the new id', () async {
    final id = await repo.create(
      studyGroup('Graphs', DateTime(2026, 11, 3, 14)),
    );

    final data = (await firestore.collection('study_groups').doc(id).get())
        .data()!;
    expect(data['topic'], 'Graphs');
    expect(data['meetsAt'], isA<Timestamp>());
    expect(data['open'], isTrue);
  });

  test('watchUpcoming lists the next meeting first and updates live', () async {
    final stream = repo.watchUpcoming();

    await repo.create(studyGroup('Later', DateTime(2026, 11, 5)));
    await repo.create(studyGroup('Sooner', DateTime(2026, 11, 4)));

    await expectLater(
      stream,
      emitsThrough(
        predicate<List<StudyGroup>>(
          (groups) =>
              groups.length == 2 &&
              groups.first.topic == 'Sooner' &&
              groups.last.topic == 'Later',
        ),
      ),
    );
  });

  test('close changes only the open field', () async {
    final id = await repo.create(studyGroup('Graphs', DateTime(2026, 11, 3)));

    await repo.close(id);

    final data = (await firestore.collection('study_groups').doc(id).get())
        .data()!;
    expect(data['open'], isFalse);
    expect(data['topic'], 'Graphs');
  });

  test('remove deletes the document', () async {
    final id = await repo.create(studyGroup('Graphs', DateTime(2026, 11, 3)));

    await repo.remove(id);

    expect((await firestore.collection('study_groups').get()).docs, isEmpty);
  });

  group('GroupFailure.fromFirebase', () {
    GroupFailure map(String code) => GroupFailure.fromFirebase(
      FirebaseException(plugin: 'cloud_firestore', code: code),
    );

    test('a rule that denies the write becomes NotAllowed', () {
      expect(map('permission-denied'), isA<NotAllowed>());
    });

    test('no connection becomes NoConnection', () {
      expect(map('unavailable'), isA<NoConnection>());
    });

    test('a missing document becomes GroupGone', () {
      expect(map('not-found'), isA<GroupGone>());
    });

    test('any other code keeps the code', () {
      expect(
        map('aborted'),
        isA<GroupError>().having((e) => e.code, 'code', 'aborted'),
      );
    });
  });
}
