// Week 10 stream examples: a short revision before the Firestore part of
// the notes ("Streams: a short revision"). The tests in
// test/exercises/stream_examples_test.dart show what each one does.

/// Emits [from], [from]-1, ..., 1, 0 with [interval] between values.
Stream<int> countdown(
  int from, {
  Duration interval = const Duration(milliseconds: 5),
}) async* {
  for (var i = from; i >= 0; i--) {
    await Future<void>.delayed(interval);
    yield i;
  }
}

/// Sums every value the stream emits. Ends when the stream is closed.
Future<int> sumStream(Stream<int> values) async {
  var total = 0;
  await for (final v in values) {
    total += v;
  }
  return total;
}

/// Turns each value into a label as it arrives. A Firestore query works
/// the same way: `snapshots().map(...)` turns each new snapshot into a
/// new list of domain objects.
Stream<String> labels(Stream<int> values) => values.map((v) => 'T-$v');
