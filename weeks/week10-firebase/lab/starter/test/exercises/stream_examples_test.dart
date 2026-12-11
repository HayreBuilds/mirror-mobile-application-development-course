// Tests for the stream examples. They pass from the start.
import 'package:campus_companion/exercises/stream_examples.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('countdown emits from n to 0', () async {
    expect(await countdown(3).toList(), [3, 2, 1, 0]);
  });

  test('sumStream adds every value', () async {
    expect(await sumStream(countdown(4)), 10);
    expect(await sumStream(Stream.fromIterable([5, 5])), 10);
  });

  test('labels maps each value as it arrives', () async {
    expect(await labels(countdown(2)).toList(), ['T-2', 'T-1', 'T-0']);
  });
}
