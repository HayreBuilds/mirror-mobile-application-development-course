import 'package:campus_companion/features/lost_found/data/lost_found_repository.dart';
import 'package:campus_companion/features/lost_found/domain/lost_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

/// `fake_cloud_firestore` implements the Firestore API in memory,
/// including snapshots and queries, so the repository can be tested
/// without a project or an emulator.
void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreLostFoundRepository repo;

  LostItem item({
    String id = '',
    String title = 'Blue backpack',
    ItemStatus status = ItemStatus.lost,
    String uid = 'sara',
    DateTime? at,
  }) =>
      LostItem(
        id: id,
        title: title,
        description: 'Left in the library',
        status: status,
        authorUid: uid,
        authorName: 'Sara',
        createdAt: at ?? DateTime(2026, 10, 1, 12),
      );

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = FirestoreLostFoundRepository(firestore);
  });

  test('add writes a document with the mapped fields', () async {
    await repo.add(item());

    final docs = await firestore.collection('lost_found').get();
    final data = docs.docs.single.data();
    expect(data['title'], 'Blue backpack');
    expect(data['status'], 'lost');
    expect(data['authorUid'], 'sara');
    expect(data['createdAt'], isA<Timestamp>());
  });

  test('watchItems emits newest first and updates live', () async {
    final stream = repo.watchItems();

    await repo.add(item(title: 'Older', at: DateTime(2026, 10, 1)));
    await repo.add(item(title: 'Newer', at: DateTime(2026, 10, 2)));

    await expectLater(
      stream,
      emitsThrough(
        predicate<List<LostItem>>(
          (items) =>
              items.length == 2 &&
              items.first.title == 'Newer' &&
              items.last.title == 'Older',
        ),
      ),
    );
  });

  test('updateStatus changes only the status', () async {
    await repo.add(item());
    final id = (await firestore.collection('lost_found').get()).docs.single.id;

    await repo.updateStatus(id, ItemStatus.returned);

    final data = (await firestore.collection('lost_found').doc(id).get()).data()!;
    expect(data['status'], 'returned');
    expect(data['title'], 'Blue backpack');
  });

  test('delete removes the document', () async {
    await repo.add(item());
    final id = (await firestore.collection('lost_found').get()).docs.single.id;

    await repo.delete(id);

    expect((await firestore.collection('lost_found').get()).docs, isEmpty);
  });

  test('a document with an unknown status produces an error on the stream',
      () async {
    await firestore.collection('lost_found').add({
      'title': 'Broken',
      'description': '',
      'status': 'nonsense',
      'authorUid': 'sara',
      'authorName': 'Sara',
      'createdAt': Timestamp.fromDate(DateTime(2026)),
    });

    await expectLater(repo.watchItems(), emitsError(isA<FormatException>()));
  });

  test('isOwnedBy only matches the author', () {
    final post = item(uid: 'sara');
    expect(post.isOwnedBy('sara'), isTrue);
    expect(post.isOwnedBy('abel'), isFalse);
    expect(post.isOwnedBy(null), isFalse);
  });
}
