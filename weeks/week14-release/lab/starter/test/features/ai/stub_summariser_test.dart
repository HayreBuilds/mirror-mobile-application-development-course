import 'package:campus_companion/features/ai/data/stub_summariser.dart';
import 'package:campus_companion/features/ai/domain/summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const summariser = StubSummariser();

  test('returns the first sentence', () async {
    final summary = await summariser.summarise(
      'Meet Abel at the library. Bring the notes. Do not forget the key.',
    );

    expect(summary.text, startsWith('Meet Abel at the library.'));
    expect(summary.source, SummarySource.stub);
  });

  test(
    'an Amharic note ends its first sentence at the Ethiopic full stop',
    () async {
      final summary = await summariser.summarise(
        'ስብሰባው ነገ በቤተ መጻሕፍት ነው። ደብተር አምጡ።',
      );

      expect(summary.text.split(' (about:').first, 'ስብሰባው ነገ በቤተ መጻሕፍት ነው።');
    },
  );

  test('the Ethiopic full stop ends a sentence without a space', () async {
    final summary = await summariser.summarise('ስብሰባው ነገ ነው።ደብተር አምጡ።');

    expect(summary.text.split(' (about:').first, 'ስብሰባው ነገ ነው።');
  });

  test('keywords never contain the Ethiopic full stop', () async {
    final summary = await summariser.summarise('ደብተር አምጡ። ደብተር አምጡ።');

    expect(summary.text, endsWith('(about: ደብተር)'));
  });

  test('cuts a very long first sentence', () async {
    final long = List.filled(60, 'word').join(' ');

    final summary = await summariser.summarise(long);

    expect(summary.text, contains('…'));
    expect(summary.text.split(' ').length, lessThan(40));
  });

  test('handles an empty note without throwing', () async {
    final summary = await summariser.summarise('   ');

    expect(summary.text, isEmpty);
  });

  test('never sends data off the device', () {
    expect(summariser.sendsDataOffDevice, isFalse);
  });

  test('the disclosure names the source', () async {
    final summary = await summariser.summarise('A note about the library.');

    expect(summary.disclosure, contains('Offline stub'));
    expect(summary.disclosure, contains('Check it'));
  });
}
